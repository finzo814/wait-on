# WaitOn 2.0 — All-in-One Life Management

WaitOn is a personal life-management app for general users. It helps organize everyday activities, routines, goals, reminders, and progress in one place.

## Main features

1. **Daily Planner** — today's schedule, overdue activities, habits, and active goals.
2. **Task Management** — create, edit, complete, and delete activities with priority and category.
3. **Habit Tracker** — create habits for selected weekdays, check in each day, and view streaks.
4. **Goals & Targets** — set measurable goals, deadlines, units, and update progress.
5. **Smart Reminder** — choose a normal notification or a full alarm for each activity. Full Alarm repeats the device's default alarm tone and vibration until stopped, with a 5-minute Android snooze action.
6. **Calendar Planner** — monthly calendar with scheduled activities by date.
7. **Activity Tagging** — create, rename, and delete custom categories used across activities, habits, and goals.
8. **Focus Dashboard** — real statistics from saved activities and habit check-ins. No fabricated focus-time percentages.
9. **Weekly Report** — weekly completion trends and summaries calculated from actual saved dates.
10. **Search & Filter** — search activities and filter by status or category.
11. **Recurring Activities** — daily, weekly, and monthly repeats; the next occurrence is created when the current one is marked complete.
12. **Subtask Management** — split an activity into smaller checklist steps.

## Removed from the app navigation

- Wait Time Tracker
- Legacy Calendar Page (`calendar_page.dart`)
- Focus Timer

The retained calendar experience is `CalendarPlanner`. Focus Dashboard and Weekly Report do not depend on a focus timer; their numbers are calculated from activities and completion timestamps.

## Run the project

Use a recent stable Flutter SDK (the supplied lockfile was generated with Flutter 3.44 / Dart 3.12).

The `flutter_test` SDK dependency is included for the automated tests. The `alarm` package provides native looping alarms and the `permission_handler` package requests Android exact-alarm access. Run `flutter pub get` first to refresh the package configuration and lockfile.

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

For Android, open the folder in Android Studio or run `flutter run` with an Android device/emulator connected. Android notification permission is requested when the app starts. The OS may still apply battery and notification delivery restrictions.

## Data and migration

- Data is stored locally using `shared_preferences`.
- Existing WaitOn `tasks` and `wishes` entries are read and migrated into the updated activity and goal models when the app starts.
- Existing task checklist fields (`steps` / `completedSteps`) are migrated to subtasks.
- No cloud account or cross-device synchronization is implemented in this version. Back up app data before uninstalling the old app or clearing its storage.

## Notes and limitations

- Normal reminders are local notifications. Full Alarm uses the device's default alarm tone, repeats sound and vibration until stopped, and offers a 5-minute Snooze action on Android. It requires notification permission and Android's Alarms & reminders special access. Full-screen display also depends on Android's full-screen-intent permission and device settings. Web builds do not schedule native alarms.
- Recurring activities generate their next occurrence after the current occurrence is marked complete. If an occurrence is never completed, the next one is not generated automatically.
- Weekly statistics use the device's current calendar week (Monday–Sunday) and stored completion timestamps. New reports become more useful as the app accumulates real activity history.
- Smart Capture (voice/OCR) is available as an optional input action in the Activity menu. Camera-based AI interpretation requires a separately hosted endpoint configured with `--dart-define=WAITON_VISION_URL=...`; no API key or AI service is bundled.
- Flutter SDK was not available in the build environment used to prepare this archive. Source and regression tests were updated, but `flutter pub get`, `flutter analyze`, `flutter test`, and device/emulator builds could not be executed here. Run the commands above after extracting the ZIP.
