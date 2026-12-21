import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/waiton_store.dart';
import '../widgets/activity_widgets.dart';

class HomeDashboard extends StatelessWidget {
  const HomeDashboard({super.key, required this.store, required this.onAddActivity});

  final WaitOnStore store;
  final VoidCallback onAddActivity;

  bool _sameDay(DateTime first, DateTime second) =>
      first.year == second.year && first.month == second.month && first.day == second.day;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final todaysActivities = store.activities.where((item) =>
            item.scheduledAt != null && _sameDay(item.scheduledAt!, today)).toList()
          ..sort((a, b) => a.scheduledAt!.compareTo(b.scheduledAt!));
        final overdue = store.activities.where((item) =>
            !item.isDone && item.scheduledAt != null && item.scheduledAt!.isBefore(today)).toList()
          ..sort((a, b) => a.scheduledAt!.compareTo(b.scheduledAt!));
        final completedToday = store.activities.where((item) =>
            item.completedAt != null && _sameDay(item.completedAt!, today)).length;
        final openToday = todaysActivities.where((item) => !item.isDone).length;
        final dueHabits = store.habits.where((habit) => habit.isScheduledOn(today)).toList();

        return ListView(
          padding: const EdgeInsets.only(bottom: 28),
          children: [
            Text(
              DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(now),
              style: const TextStyle(color: Color(0xff52525B), fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 5),
            const Text('Atur hari, satu langkah demi satu langkah.', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: waitOnYellow,
                border: Border.all(color: waitOnInk, width: 1.7),
                borderRadius: BorderRadius.circular(14),
                boxShadow: const [BoxShadow(color: waitOnInk, offset: Offset(4, 4))],
              ),
              child: Row(children: [
                const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Mulai dari yang penting.', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                  SizedBox(height: 4),
                  Text('Catat pekerjaan, rutinitas, dan hal yang ingin kamu capai.', style: TextStyle(fontSize: 12)),
                ])),
                const SizedBox(width: 8),
                IconButton.filled(
                  style: IconButton.styleFrom(backgroundColor: Colors.white, foregroundColor: waitOnInk, side: const BorderSide(color: waitOnInk, width: 1.5)),
                  onPressed: onAddActivity,
                  icon: const Icon(Icons.add),
                  tooltip: 'Tambah aktivitas',
                ),
              ]),
            ),
            const SizedBox(height: 18),
            Row(children: [
              Expanded(child: _HomeStat(value: '${todaysActivities.length}', label: 'Terjadwal hari ini', color: waitOnLavender)),
              const SizedBox(width: 9),
              Expanded(child: _HomeStat(value: '$completedToday', label: 'Selesai hari ini', color: waitOnMint)),
              const SizedBox(width: 9),
              Expanded(child: _HomeStat(value: '$openToday', label: 'Belum selesai', color: const Color(0xffFDE68A))),
            ]),
            const SizedBox(height: 22),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Agenda hari ini', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
              TextButton(onPressed: onAddActivity, child: const Text('Tambah aktivitas')),
            ]),
            if (todaysActivities.isEmpty)
              const _HomeEmpty(text: 'Belum ada agenda untuk hari ini. Tambahkan aktivitas atau atur jadwal di Kalender.'),
            ...todaysActivities.map((activity) => ActivityCard(
                  activity: activity,
                  onToggle: () => store.toggleActivity(activity),
                  onOpen: () => showActivityDetails(context, activity, store),
                )),
            if (overdue.isNotEmpty) ...[
              const SizedBox(height: 14),
              const Text('Perlu ditinjau', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              ...overdue.take(4).map((activity) => ActivityCard(
                    activity: activity,
                    onToggle: () => store.toggleActivity(activity),
                    onOpen: () => showActivityDetails(context, activity, store),
                  )),
            ],
            const SizedBox(height: 16),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Kebiasaan hari ini', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
              Text('${dueHabits.where((habit) => habit.isDoneOn(today)).length}/${dueHabits.length}', style: const TextStyle(fontWeight: FontWeight.w800)),
            ]),
            if (dueHabits.isEmpty)
              const _HomeEmpty(text: 'Belum ada kebiasaan yang dijadwalkan hari ini. Kamu bisa membuatnya dari menu Aktivitas.'),
            ...dueHabits.map((habit) => Card(
                  child: CheckboxListTile(
                    value: habit.isDoneOn(today),
                    onChanged: (_) => store.toggleHabitToday(habit),
                    title: Text(habit.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text('${habit.category} • streak ${habit.currentStreak} hari'),
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                )),
            const SizedBox(height: 16),
            if (store.goals.isNotEmpty) ...[
              const Text('Tujuan yang sedang berjalan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              ...store.goals.where((goal) => !goal.isComplete).take(3).map((goal) => Card(
                    child: Padding(
                      padding: const EdgeInsets.all(13),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(goal.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 7),
                        LinearProgressIndicator(value: goal.progress, minHeight: 8, color: waitOnLavender),
                        const SizedBox(height: 4),
                        Text('${(goal.progress * 100).round()}% tercapai', style: const TextStyle(fontSize: 11, color: Color(0xff52525B))),
                      ]),
                    ),
                  )),
            ],
          ],
        );
      },
    );
  }
}

class _HomeStat extends StatelessWidget {
  const _HomeStat({required this.value, required this.label, required this.color});
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 13),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: waitOnInk, width: 1.3),
          borderRadius: BorderRadius.circular(10),
          boxShadow: const [BoxShadow(color: waitOnInk, offset: Offset(3, 3))],
        ),
        child: Column(children: [
          CircleAvatar(radius: 14, backgroundColor: color, child: const SizedBox.shrink()),
          const SizedBox(height: 7),
          Text(value, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
          Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, color: Color(0xff52525B))),
        ]),
      );
}

class _HomeEmpty extends StatelessWidget {
  const _HomeEmpty({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(color: Colors.white, border: Border.all(color: const Color(0xffD4D4D8)), borderRadius: BorderRadius.circular(10)),
        child: Text(text, style: const TextStyle(fontSize: 12, color: Color(0xff52525B))),
      );
}
