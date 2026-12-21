import 'package:alarm/alarm.dart';
import 'package:flutter/foundation.dart'
    show kIsWeb, debugPrint, defaultTargetPlatform, TargetPlatform;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'waiton_models.dart';

class NotificationService {
  NotificationService._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;
  static bool _alarmInitialized = false;

  static Future<void> initialize() async {
    if (kIsWeb || _initialized) return;

    // Alarm.init restores native alarms saved by the alarm plugin.
    try {
      await Alarm.init();
      _alarmInitialized = true;
    } catch (error) {
      debugPrint('WaitOn: layanan alarm penuh tidak tersedia: $error');
    }

    tzdata.initializeTimeZones();
    try {
      final localTimezone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(localTimezone));
    } catch (error) {
      debugPrint('WaitOn: zona waktu perangkat tidak tersedia: $error');
    }

    await _plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    _initialized = true;
  }

  /// Requests Android's special Alarms & reminders access.
  /// Android may open system settings; the user must grant access there.
  static Future<bool> requestAlarmPermission() async {
    if (kIsWeb || !_alarmInitialized) return false;
    if (defaultTargetPlatform != TargetPlatform.android) return true;

    try {
      final current = await Permission.scheduleExactAlarm.status;
      if (current.isGranted) return true;
      final requested = await Permission.scheduleExactAlarm.request();
      return requested.isGranted;
    } catch (error) {
      debugPrint('WaitOn: izin alarm tepat waktu gagal diperiksa: $error');
      return false;
    }
  }

  static int _notificationId(String id) {
    // Deterministic FNV-1a hash so an activity keeps the same ID
    // after the app is closed and opened again.
    var hash = 0x811c9dc5;
    for (final unit in id.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return hash;
  }

  static int _alarmId(String id) {
    final value = _notificationId('alarm:$id');
    return value == 0 ? 1 : value;
  }

  static Future<void> _cancelFullAlarm(String id) async {
    if (!_alarmInitialized) return;
    try {
      await Alarm.stop(_alarmId(id));
    } catch (error) {
      debugPrint('WaitOn: alarm untuk aktivitas $id gagal dibatalkan: $error');
    }
  }

  static Future<void> cancelActivity(String id) async {
    if (kIsWeb || !_initialized) return;
    try {
      await _plugin.cancel(_notificationId(id));
    } catch (error) {
      debugPrint('WaitOn: notifikasi aktivitas gagal dibatalkan: $error');
    }
    await _cancelFullAlarm(id);
  }

  static Future<void> _scheduleNotification(ActivityItem activity) async {
    final reminder = activity.reminderAt;
    if (reminder == null) return;

    await _plugin.zonedSchedule(
      _notificationId(activity.id),
      'WaitOn • Pengingat aktivitas',
      activity.title,
      tz.TZDateTime.from(reminder, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'waiton_reminders',
          'Pengingat WaitOn',
          channelDescription: 'Pengingat aktivitas yang dijadwalkan di WaitOn',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
        ),
        iOS: DarwinNotificationDetails(presentSound: true),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  static Future<void> _scheduleFullAlarm(ActivityItem activity) async {
    final reminder = activity.reminderAt;
    if (reminder == null || !_alarmInitialized) return;

    final scheduled = await Alarm.set(
      alarmSettings: AlarmSettings(
        id: _alarmId(activity.id),
        dateTime: reminder,
        // null uses the device's default alarm tone.
        assetAudioPath: null,
        loopAudio: true,
        vibrate: true,
        warningNotificationOnKill: false,
        androidFullScreenIntent: true,
        androidStopAlarmOnTermination: false,
        androidSnoozeDuration: const Duration(minutes: 5),
        androidAlarmClock: true,
        allowSameSecondScheduling: true,
        volumeSettings: const VolumeSettings.fixed(),
        notificationSettings: NotificationSettings(
          title: 'WaitOn • Alarm aktivitas',
          body: activity.title,
          stopButton: 'Matikan',
          androidSnoozeButton: 'Tunda 5 menit',
          androidStopAlarmOnDismiss: false,
        ),
      ),
    );

    if (!scheduled) {
      throw StateError('Alarm tidak berhasil dijadwalkan oleh sistem.');
    }
  }

  static Future<void> syncActivities(List<ActivityItem> activities) async {
    if (kIsWeb || !_initialized) return;

    final now = DateTime.now();
    for (final activity in activities) {
      final notificationId = _notificationId(activity.id);
      final reminder = activity.reminderAt;

      // Completed or disabled reminders must stop both reminder types.
      if (activity.isDone || reminder == null) {
        await _plugin.cancel(notificationId);
        await _cancelFullAlarm(activity.id);
        continue;
      }

      // Do not cancel a full alarm that may already be ringing. Past
      // reminders are never newly scheduled.
      if (!reminder.isAfter(now)) {
        if (activity.reminderMode != 'Alarm') {
          await _plugin.cancel(notificationId);
          await _cancelFullAlarm(activity.id);
        }
        continue;
      }

      // Keep only one reminder mechanism active for this activity.
      await _plugin.cancel(notificationId);
      await _cancelFullAlarm(activity.id);

      if (activity.reminderMode == 'Alarm' && _alarmInitialized) {
        try {
          await _scheduleFullAlarm(activity);
          continue;
        } catch (error) {
          debugPrint(
            'WaitOn: alarm penuh untuk ${activity.title} gagal; '
            'menggunakan notifikasi biasa: $error',
          );
        }
      }

      try {
        await _scheduleNotification(activity);
      } catch (error) {
        debugPrint(
          'WaitOn: pengingat untuk ${activity.title} gagal dijadwalkan: $error',
        );
      }
    }
  }
}
