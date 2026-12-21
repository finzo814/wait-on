import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'notification_service.dart';
import 'waiton_models.dart';

const List<String> defaultActivityCategories = [
  'Pribadi',
  'Pekerjaan',
  'Pendidikan',
  'Rumah Tangga',
  'Kesehatan',
  'Keuangan',
  'Sosial',
  'Hobi',
  'Lainnya',
];

List<Map<String, dynamic>> _decodeMapList(String? raw) {
  if (raw == null || raw.isEmpty) return [];
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    return decoded
        .whereType<Map>()
        .map((entry) => Map<String, dynamic>.from(entry))
        .toList();
  } catch (error) {
    debugPrint('WaitOn: data tersimpan tidak dapat dibaca: $error');
    return [];
  }
}

class WaitOnStore extends ChangeNotifier {
  List<ActivityItem> activities = [];
  List<HabitItem> habits = [];
  List<GoalItem> goals = [];
  List<String> categories = List<String>.from(defaultActivityCategories);
  bool isLoaded = false;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();

    // Keep the original keys to migrate existing WaitOn data without resetting it.
    final rawActivities = prefs.getString('tasks') ?? prefs.getString('activities');
    final rawGoals = prefs.getString('wishes') ?? prefs.getString('goals');
    activities = _decodeMapList(rawActivities).map(ActivityItem.fromMap).toList();
    habits = _decodeMapList(prefs.getString('habits')).map(HabitItem.fromMap).toList();
    goals = _decodeMapList(rawGoals).map(GoalItem.fromMap).toList();

    final savedCategories = prefs.getStringList('activity_categories');
    if (savedCategories != null && savedCategories.isNotEmpty) {
      categories = savedCategories;
    }
    for (final activity in activities) {
      if (!categories.contains(activity.category)) categories.add(activity.category);
    }
    for (final habit in habits) {
      if (!categories.contains(habit.category)) categories.add(habit.category);
    }
    for (final goal in goals) {
      if (!categories.contains(goal.category)) categories.add(goal.category);
    }
    if (!categories.contains('Lainnya')) categories.add('Lainnya');

    isLoaded = true;
    await _persist(notify: false);
    await NotificationService.syncActivities(activities);
    notifyListeners();
  }

  Future<void> _persist({bool notify = true}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('tasks', jsonEncode(activities.map((e) => e.toMap()).toList()));
    await prefs.setString('habits', jsonEncode(habits.map((e) => e.toMap()).toList()));
    await prefs.setString('wishes', jsonEncode(goals.map((e) => e.toMap()).toList()));
    await prefs.setStringList('activity_categories', categories);
    await NotificationService.syncActivities(activities);
    if (notify) notifyListeners();
  }

  Future<void> addActivity(ActivityItem activity) async {
    activities = [...activities, activity];
    await _persist();
  }

  Future<void> updateActivity(ActivityItem activity) async {
    final index = activities.indexWhere((item) => item.id == activity.id);
    if (index < 0) return;
    activities[index] = activity;
    await _persist();
  }

  Future<void> deleteActivity(String id) async {
    activities.removeWhere((item) => item.id == id);
    await NotificationService.cancelActivity(id);
    await _persist();
  }

  DateTime _nextOccurrence(DateTime date, String recurrence) {
    switch (recurrence) {
      case 'Setiap hari':
        return date.add(const Duration(days: 1));
      case 'Setiap minggu':
        return date.add(const Duration(days: 7));
      case 'Setiap bulan':
        final nextMonth = DateTime(date.year, date.month + 1, 1);
        final lastDay = DateTime(nextMonth.year, nextMonth.month + 1, 0).day;
        return DateTime(nextMonth.year, nextMonth.month,
            date.day > lastDay ? lastDay : date.day, date.hour, date.minute);
      default:
        return date;
    }
  }

  Future<void> toggleActivity(ActivityItem activity) async {
    final completing = !activity.isDone;
    final updated = activity.copyWith(
      status: completing ? 'Selesai' : 'Belum Mulai',
      completedAt: completing ? DateTime.now() : null,
      clearCompletedAt: !completing,
    );
    await updateActivity(updated);

    if (completing && activity.recurrence != 'Tidak berulang' && activity.scheduledAt != null) {
      final seriesId = activity.seriesId ?? activity.id;
      final nextDate = _nextOccurrence(activity.scheduledAt!, activity.recurrence);
      final alreadyCreated = activities.any((item) =>
          item.seriesId == seriesId &&
          item.scheduledAt != null &&
          item.scheduledAt!.isAtSameMomentAs(nextDate));
      if (!alreadyCreated) {
        final next = ActivityItem(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          title: activity.title,
          description: activity.description,
          category: activity.category,
          priority: activity.priority,
          status: 'Belum Mulai',
          scheduledAt: nextDate,
          reminderAt: activity.reminderAt == null ? null : nextDate,
          reminderMode: activity.reminderMode,
          createdAt: DateTime.now(),
          recurrence: activity.recurrence,
          seriesId: seriesId,
          goalId: activity.goalId,
          subtasks: activity.subtasks
              .map((item) => SubtaskItem(
                    id: DateTime.now().microsecondsSinceEpoch.toString(),
                    title: item.title,
                  ))
              .toList(),
        );
        activities.add(next);
        await _persist();
      }
    }
  }

  Future<void> addHabit(HabitItem habit) async {
    habits = [...habits, habit];
    await _persist();
  }

  Future<void> updateHabit(HabitItem habit) async {
    final index = habits.indexWhere((item) => item.id == habit.id);
    if (index < 0) return;
    habits[index] = habit;
    await _persist();
  }

  Future<void> deleteHabit(String id) async {
    habits.removeWhere((item) => item.id == id);
    await _persist();
  }

  Future<void> toggleHabitToday(HabitItem habit) async {
    final today = dateKey(DateTime.now());
    final dates = List<String>.from(habit.completedDates);
    if (dates.contains(today)) {
      dates.remove(today);
    } else {
      dates.add(today);
    }
    await updateHabit(habit.copyWith(completedDates: dates));
  }

  Future<void> addGoal(GoalItem goal) async {
    goals = [...goals, goal];
    await _persist();
  }

  Future<void> updateGoal(GoalItem goal) async {
    final index = goals.indexWhere((item) => item.id == goal.id);
    if (index < 0) return;
    goals[index] = goal;
    await _persist();
  }

  Future<void> deleteGoal(String id) async {
    goals.removeWhere((item) => item.id == id);
    await _persist();
  }

  Future<bool> addCategory(String value) async {
    final category = value.trim();
    if (category.isEmpty || category.toLowerCase() == 'semua' || categories.any((item) => item.toLowerCase() == category.toLowerCase())) {
      return false;
    }
    categories = [...categories, category]..sort((a, b) => a.compareTo(b));
    await _persist();
    return true;
  }

  Future<bool> renameCategory(String oldValue, String newValue) async {
    final value = newValue.trim();
    if (value.isEmpty || value.toLowerCase() == 'semua' ||
        categories.any((item) => item.toLowerCase() == value.toLowerCase() && item != oldValue)) {
      return false;
    }
    final index = categories.indexOf(oldValue);
    if (index < 0) return false;
    categories[index] = value;
    activities = activities
        .map((item) => item.category == oldValue ? item.copyWith(category: value) : item)
        .toList();
    habits = habits
        .map((item) => item.category == oldValue ? item.copyWith(category: value) : item)
        .toList();
    goals = goals
        .map((item) => item.category == oldValue ? item.copyWith(category: value) : item)
        .toList();
    await _persist();
    return true;
  }

  Future<void> deleteCategory(String value) async {
    if (value == 'Lainnya') return;
    categories.remove(value);
    if (!categories.contains('Lainnya')) categories.add('Lainnya');
    activities = activities
        .map((item) => item.category == value ? item.copyWith(category: 'Lainnya') : item)
        .toList();
    habits = habits
        .map((item) => item.category == value ? item.copyWith(category: 'Lainnya') : item)
        .toList();
    goals = goals
        .map((item) => item.category == value ? item.copyWith(category: 'Lainnya') : item)
        .toList();
    await _persist();
  }
}
