String dateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

DateTime? parseDate(dynamic value) {
  if (value == null) return null;
  return DateTime.tryParse(value.toString());
}

class SubtaskItem {
  const SubtaskItem({required this.id, required this.title, this.isDone = false});

  final String id;
  final String title;
  final bool isDone;

  factory SubtaskItem.fromMap(Map<String, dynamic> map) => SubtaskItem(
        id: (map['id'] ?? DateTime.now().microsecondsSinceEpoch).toString(),
        title: (map['title'] ?? '').toString(),
        isDone: map['isDone'] == true || map['done'] == true,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'isDone': isDone,
      };

  SubtaskItem copyWith({String? title, bool? isDone}) => SubtaskItem(
        id: id,
        title: title ?? this.title,
        isDone: isDone ?? this.isDone,
      );
}

class ActivityItem {
  const ActivityItem({
    required this.id,
    required this.title,
    this.description = '',
    this.category = 'Pribadi',
    this.priority = 'Sedang',
    this.status = 'Belum Mulai',
    this.scheduledAt,
    this.reminderAt,
    this.reminderMode = 'Notifikasi',
    this.completedAt,
    this.createdAt,
    this.recurrence = 'Tidak berulang',
    this.seriesId,
    this.goalId,
    this.subtasks = const [],
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final String priority;
  final String status;
  final DateTime? scheduledAt;
  final DateTime? reminderAt;
  final String reminderMode;
  final DateTime? completedAt;
  final DateTime? createdAt;
  final String recurrence;
  final String? seriesId;
  final String? goalId;
  final List<SubtaskItem> subtasks;

  bool get isDone => status == 'Selesai';

  factory ActivityItem.fromMap(Map<String, dynamic> map) {
    final oldSteps = map['steps'] is List ? (map['steps'] as List) : const [];
    final oldCompleted = map['completedSteps'] is List
        ? (map['completedSteps'] as List).map((e) => e.toString()).toSet()
        : <String>{};
    final rawSubtasks = map['subtasks'];
    List<SubtaskItem> parsedSubtasks;
    if (rawSubtasks is List && rawSubtasks.isNotEmpty) {
      parsedSubtasks = rawSubtasks
          .whereType<Map>()
          .map((e) => SubtaskItem.fromMap(Map<String, dynamic>.from(e)))
          .toList();
    } else {
      parsedSubtasks = oldSteps
          .map((e) => SubtaskItem(
                id: '${map['id'] ?? 'legacy'}-${oldSteps.indexOf(e)}',
                title: e.toString(),
                isDone: oldCompleted.contains(e.toString()),
              ))
          .toList();
    }

    final rawStatus = (map['status'] ?? '').toString();
    final isDone = map['done'] == true || rawStatus == 'Selesai';
    final status = isDone
        ? 'Selesai'
        : (rawStatus == 'Dalam Proses' ? 'Dalam Proses' : 'Belum Mulai');

    return ActivityItem(
      id: (map['id'] ?? DateTime.now().microsecondsSinceEpoch).toString(),
      title: (map['title'] ?? 'Aktivitas tanpa judul').toString(),
      description: (map['description'] ?? '').toString(),
      category: (map['category'] ?? 'Pribadi').toString(),
      priority: (map['priority'] ?? 'Sedang').toString(),
      status: status,
      scheduledAt: parseDate(map['scheduledAt'] ?? map['date']),
      reminderAt: parseDate(map['reminderAt']),
      reminderMode: (map['reminderMode'] ?? 'Notifikasi').toString(),
      completedAt: parseDate(map['completedAt']),
      createdAt: parseDate(map['createdAt']) ?? DateTime.now(),
      recurrence: (map['recurrence'] ?? map['repeat'] ?? 'Tidak berulang').toString(),
      seriesId: map['seriesId']?.toString(),
      goalId: (map['goalId'] ?? map['wishId'])?.toString(),
      subtasks: parsedSubtasks,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category,
        'priority': priority,
        'status': status,
        'done': isDone,
        'scheduledAt': scheduledAt?.toIso8601String(),
        // Keep the legacy date key so older WaitOn builds can still read activities.
        'date': scheduledAt?.toIso8601String(),
        'reminderAt': reminderAt?.toIso8601String(),
        'reminderMode': reminderMode,
        'completedAt': completedAt?.toIso8601String(),
        'createdAt': createdAt?.toIso8601String(),
        'recurrence': recurrence,
        'repeat': recurrence,
        'seriesId': seriesId,
        'goalId': goalId,
        'wishId': goalId,
        'subtasks': subtasks.map((e) => e.toMap()).toList(),
        'steps': subtasks.map((e) => e.title).toList(),
        'completedSteps': subtasks.where((e) => e.isDone).map((e) => e.title).toList(),
      };

  ActivityItem copyWith({
    String? title,
    String? description,
    String? category,
    String? priority,
    String? status,
    DateTime? scheduledAt,
    bool clearScheduledAt = false,
    DateTime? reminderAt,
    bool clearReminderAt = false,
    String? reminderMode,
    DateTime? completedAt,
    bool clearCompletedAt = false,
    String? recurrence,
    String? seriesId,
    String? goalId,
    List<SubtaskItem>? subtasks,
  }) {
    return ActivityItem(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      scheduledAt: clearScheduledAt ? null : (scheduledAt ?? this.scheduledAt),
      reminderAt: clearReminderAt ? null : (reminderAt ?? this.reminderAt),
      reminderMode: reminderMode ?? this.reminderMode,
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
      createdAt: createdAt,
      recurrence: recurrence ?? this.recurrence,
      seriesId: seriesId ?? this.seriesId,
      goalId: goalId ?? this.goalId,
      subtasks: subtasks ?? this.subtasks,
    );
  }
}

class HabitItem {
  const HabitItem({
    required this.id,
    required this.title,
    this.description = '',
    this.category = 'Pribadi',
    this.daysOfWeek = const [1, 2, 3, 4, 5, 6, 7],
    this.completedDates = const [],
    this.createdAt,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final List<int> daysOfWeek;
  final List<String> completedDates;
  final DateTime? createdAt;

  factory HabitItem.fromMap(Map<String, dynamic> map) => HabitItem(
        id: (map['id'] ?? DateTime.now().microsecondsSinceEpoch).toString(),
        title: (map['title'] ?? 'Kebiasaan baru').toString(),
        description: (map['description'] ?? '').toString(),
        category: (map['category'] ?? 'Pribadi').toString(),
        daysOfWeek: (map['daysOfWeek'] is List)
            ? (map['daysOfWeek'] as List)
                .whereType<num>()
                .map((e) => e.toInt())
                .where((e) => e >= 1 && e <= 7)
                .toSet()
                .toList()
            : const [1, 2, 3, 4, 5, 6, 7],
        completedDates: (map['completedDates'] is List)
            ? (map['completedDates'] as List).map((e) => e.toString()).toSet().toList()
            : <String>[],
        createdAt: parseDate(map['createdAt']) ?? DateTime.now(),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category,
        'daysOfWeek': daysOfWeek,
        'completedDates': completedDates,
        'createdAt': createdAt?.toIso8601String(),
      };

  bool isScheduledOn(DateTime date) => daysOfWeek.contains(date.weekday);
  bool isDoneOn(DateTime date) => completedDates.contains(dateKey(date));

  int get currentStreak {
    var cursor = DateTime.now();
    if (!isScheduledOn(cursor) || !isDoneOn(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var count = 0;
    var checkedDays = 0;
    while (checkedDays < 366) {
      if (isScheduledOn(cursor)) {
        if (!isDoneOn(cursor)) break;
        count++;
      }
      cursor = cursor.subtract(const Duration(days: 1));
      checkedDays++;
    }
    return count;
  }

  int get completionsLastSevenDays {
    final today = DateTime.now();
    return List.generate(7, (i) => today.subtract(Duration(days: i)))
        .where(isDoneOn)
        .length;
  }

  int get scheduledDaysLastSevenDays {
    final today = DateTime.now();
    return List.generate(7, (i) => today.subtract(Duration(days: i)))
        .where(isScheduledOn)
        .length;
  }

  HabitItem copyWith({
    String? title,
    String? description,
    String? category,
    List<int>? daysOfWeek,
    List<String>? completedDates,
  }) =>
      HabitItem(
        id: id,
        title: title ?? this.title,
        description: description ?? this.description,
        category: category ?? this.category,
        daysOfWeek: daysOfWeek ?? this.daysOfWeek,
        completedDates: completedDates ?? this.completedDates,
        createdAt: createdAt,
      );
}

class GoalItem {
  const GoalItem({
    required this.id,
    required this.title,
    this.description = '',
    this.category = 'Pribadi',
    this.currentValue = 0,
    this.targetValue = 1,
    this.unit = '',
    this.dueDate,
    this.createdAt,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final double currentValue;
  final double targetValue;
  final String unit;
  final DateTime? dueDate;
  final DateTime? createdAt;

  double get progress => targetValue <= 0 ? 0 : (currentValue / targetValue).clamp(0, 1).toDouble();
  bool get isComplete => targetValue > 0 && currentValue >= targetValue;

  factory GoalItem.fromMap(Map<String, dynamic> map) => GoalItem(
        id: (map['id'] ?? DateTime.now().microsecondsSinceEpoch).toString(),
        title: (map['title'] ?? 'Tujuan baru').toString(),
        description: (map['description'] ?? '').toString(),
        category: (map['category'] ?? 'Pribadi').toString(),
        currentValue: (map['currentValue'] as num?)?.toDouble() ?? (map['done'] == true ? 1 : 0),
        targetValue: (map['targetValue'] as num?)?.toDouble() ?? 1,
        unit: (map['unit'] ?? '').toString(),
        dueDate: parseDate(map['dueDate']),
        createdAt: parseDate(map['createdAt']) ?? DateTime.now(),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category,
        'currentValue': currentValue,
        'targetValue': targetValue,
        'unit': unit,
        'dueDate': dueDate?.toIso8601String(),
        'createdAt': createdAt?.toIso8601String(),
      };

  GoalItem copyWith({
    String? title,
    String? description,
    String? category,
    double? currentValue,
    double? targetValue,
    String? unit,
    DateTime? dueDate,
    bool clearDueDate = false,
  }) =>
      GoalItem(
        id: id,
        title: title ?? this.title,
        description: description ?? this.description,
        category: category ?? this.category,
        currentValue: currentValue ?? this.currentValue,
        targetValue: targetValue ?? this.targetValue,
        unit: unit ?? this.unit,
        dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
        createdAt: createdAt,
      );
}

DateTime startOfWeek(DateTime date) {
  final day = DateTime(date.year, date.month, date.day);
  return day.subtract(Duration(days: day.weekday - 1));
}
