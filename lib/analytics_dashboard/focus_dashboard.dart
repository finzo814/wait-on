import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/waiton_models.dart';
import '../widgets/activity_widgets.dart';

class FocusDashboard extends StatelessWidget {
  const FocusDashboard({super.key, required this.activities, required this.habits});

  final List<ActivityItem> activities;
  final List<HabitItem> habits;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final weekStart = startOfWeek(now);
    final weekEnd = weekStart.add(const Duration(days: 7));
    final completedThisWeek = activities.where((item) {
      final completedAt = item.completedAt;
      return completedAt != null &&
          !completedAt.isBefore(weekStart) &&
          completedAt.isBefore(weekEnd);
    }).toList();
    final completedTotal = activities.where((item) => item.isDone).length;
    final openTotal = activities.length - completedTotal;
    final overdue = activities.where((item) =>
        !item.isDone && item.scheduledAt != null && item.scheduledAt!.isBefore(now)).length;
    final completionRate = activities.isEmpty ? 0.0 : completedTotal / activities.length;

    final dailyCounts = List<int>.generate(7, (index) {
      final day = weekStart.add(Duration(days: index));
      return completedThisWeek.where((item) =>
          item.completedAt != null &&
          item.completedAt!.year == day.year &&
          item.completedAt!.month == day.month &&
          item.completedAt!.day == day.day).length;
    });
    final maxDaily = math.max(1, dailyCounts.fold<int>(0, (a, b) => a > b ? a : b));

    final categoryCounts = <String, int>{};
    for (final activity in activities) {
      categoryCounts[activity.category] = (categoryCounts[activity.category] ?? 0) + 1;
    }
    final sortedCategories = categoryCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final habitsDoneThisWeek = habits.fold<int>(
      0,
      (sum, habit) => sum + habit.completionsLastSevenDays,
    );

    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        const Text('Focus Dashboard', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
        const SizedBox(height: 5),
        const Text(
          'Ringkasan berdasarkan aktivitas yang benar-benar tercatat di WaitOn. Tidak menggunakan data timer atau angka contoh.',
          style: TextStyle(color: Color(0xff52525B)),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _InsightStat(label: 'Aktivitas', value: '${activities.length}', icon: Icons.checklist_rounded, color: waitOnLavender),
            _InsightStat(label: 'Selesai', value: '$completedTotal', icon: Icons.task_alt, color: waitOnMint),
            _InsightStat(label: 'Belum selesai', value: '$openTotal', icon: Icons.pending_actions, color: const Color(0xffFDE68A)),
            _InsightStat(label: 'Terlambat', value: '$overdue', icon: Icons.warning_amber_rounded, color: const Color(0xffFFB4AB)),
          ],
        ),
        const SizedBox(height: 16),
        _InsightPanel(
          title: 'Tingkat penyelesaian keseluruhan',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Aktivitas selesai dibanding seluruh aktivitas'),
                  Text('${(completionRate * 100).round()}%', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20)),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  minHeight: 13,
                  value: completionRate,
                  backgroundColor: const Color(0xffE4E4E7),
                  color: const Color(0xff15803D),
                ),
              ),
            ],
          ),
        ),
        _InsightPanel(
          title: 'Aktivitas selesai per hari',
          subtitle: 'Minggu ini • ${DateFormat('dd MMM', 'id_ID').format(weekStart)} – ${DateFormat('dd MMM', 'id_ID').format(weekEnd.subtract(const Duration(days: 1)))}',
          child: SizedBox(
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (index) {
                final day = weekStart.add(Duration(days: index));
                final count = dailyCounts[index];
                final double barHeight = count == 0 ? 5.0 : (18 + (count / maxDaily) * 78.0).toDouble();
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text('$count', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 5),
                      Container(
                        width: 22,
                        height: barHeight,
                        decoration: BoxDecoration(
                          color: count == 0 ? const Color(0xffE4E4E7) : waitOnLavender,
                          border: Border.all(color: waitOnInk, width: 1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(DateFormat('EE', 'id_ID').format(day), style: const TextStyle(fontSize: 11)),
                    ],
                  ),
                );
              }),
            ),
          ),
        ),
        _InsightPanel(
          title: 'Aktivitas berdasarkan kategori',
          child: sortedCategories.isEmpty
              ? const Text('Belum ada data kategori. Tambahkan aktivitas untuk mulai melihat distribusi.')
              : Column(
                  children: sortedCategories.take(8).map((entry) {
                    final ratio = activities.isEmpty ? 0.0 : entry.value / activities.length;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(child: Text(entry.key, style: const TextStyle(fontWeight: FontWeight.w700))),
                              Text('${entry.value} aktivitas'),
                            ],
                          ),
                          const SizedBox(height: 5),
                          LinearProgressIndicator(value: ratio, minHeight: 8, color: waitOnLavender, backgroundColor: const Color(0xffF1F1F1)),
                        ],
                      ),
                    );
                  }).toList(),
                ),
        ),
        _InsightPanel(
          title: 'Kebiasaan 7 hari terakhir',
          child: Row(
            children: [
              const Icon(Icons.repeat, size: 30),
              const SizedBox(width: 12),
              Expanded(child: Text('$habitsDoneThisWeek check-in kebiasaan tercatat dalam 7 hari terakhir.')),
            ],
          ),
        ),
        if (completedThisWeek.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text('Belum ada aktivitas yang diselesaikan minggu ini. Data akan muncul setelah aktivitas ditandai selesai.'),
          ),
      ],
    );
  }
}

class _InsightStat extends StatelessWidget {
  const _InsightStat({required this.label, required this.value, required this.icon, required this.color});
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 155,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: waitOnInk, width: 1.5),
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [BoxShadow(color: waitOnInk, offset: Offset(3, 3))],
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            CircleAvatar(backgroundColor: color, child: Icon(icon, color: waitOnInk)),
            const SizedBox(height: 10),
            Text(value, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
            Text(label, style: const TextStyle(fontSize: 12, color: Color(0xff52525B))),
          ]),
        ),
      );
}

class _InsightPanel extends StatelessWidget {
  const _InsightPanel({required this.title, required this.child, this.subtitle});
  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 14, right: 3),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: waitOnInk, width: 1.5),
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [BoxShadow(color: waitOnInk, offset: Offset(3, 3))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
          if (subtitle != null) ...[
            const SizedBox(height: 3),
            Text(subtitle!, style: const TextStyle(fontSize: 12, color: Color(0xff52525B))),
          ],
          const SizedBox(height: 14),
          child,
        ]),
      );
}
