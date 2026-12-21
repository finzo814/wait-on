import 'package:flutter_test/flutter_test.dart';
import 'package:waiton_flutter/data/waiton_models.dart';

void main() {
  group('WaitOn data migration', () {
    test('legacy activity fields are mapped to the current model', () {
      final activity = ActivityItem.fromMap({
        'id': 12,
        'title': 'Menyelesaikan pekerjaan',
        'category': 'Kerja',
        'done': false,
        'steps': ['Buat kerangka', 'Periksa hasil'],
        'completedSteps': ['Buat kerangka'],
      });

      expect(activity.id, '12');
      expect(activity.category, 'Kerja');
      expect(activity.subtasks, hasLength(2));
      expect(activity.subtasks.first.isDone, isTrue);
      expect(activity.subtasks.last.isDone, isFalse);
    });

    test('legacy completed goals are migrated as completed targets', () {
      final goal = GoalItem.fromMap({
        'id': 7,
        'title': 'Target lama',
        'done': true,
      });

      expect(goal.id, '7');
      expect(goal.progress, 1);
      expect(goal.isComplete, isTrue);
    });

    test('activity reminder mode is backward compatible and persists', () {
      final legacy = ActivityItem.fromMap({
        'id': 'legacy-reminder',
        'title': 'Aktivitas lama',
      });
      expect(legacy.reminderMode, 'Notifikasi');

      final alarmActivity = ActivityItem.fromMap({
        'id': 'alarm-reminder',
        'title': 'Minum obat',
        'reminderAt': '2026-12-14T08:00:00.000',
        'reminderMode': 'Alarm',
      });
      final restored = ActivityItem.fromMap(alarmActivity.toMap());

      expect(restored.reminderMode, 'Alarm');
      expect(restored.reminderAt, isNotNull);
    });
  });
}
