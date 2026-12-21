import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/waiton_models.dart';
import '../widgets/activity_widgets.dart';

class WeeklyReport extends StatelessWidget {
  const WeeklyReport({super.key, required this.activities});

  final List<ActivityItem> activities;

  @override
  Widget build(BuildContext context) {
    final start = startOfWeek(DateTime.now());
    final end = start.add(const Duration(days: 7));
    final scheduledThisWeek = activities.where((item) {
      final date = item.scheduledAt;
      return date != null && !date.isBefore(start) && date.isBefore(end);
    }).toList();
    final completedThisWeek = activities.where((item) {
      final date = item.completedAt;
      return date != null && !date.isBefore(start) && date.isBefore(end);
    }).toList();
    final openThisWeek = scheduledThisWeek.where((item) => !item.isDone).length;
    final overdue = activities.where((item) =>
        !item.isDone && item.scheduledAt != null && item.scheduledAt!.isBefore(DateTime.now())).length;

    final dayNames = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    final dailyCounts = List<int>.generate(7, (index) {
      final day = start.add(Duration(days: index));
      return completedThisWeek.where((item) =>
          item.completedAt!.year == day.year &&
          item.completedAt!.month == day.month &&
          item.completedAt!.day == day.day).length;
    });
    final maxCount = math.max(1, dailyCounts.fold<int>(0, (a, b) => a > b ? a : b));

    final categories = <String, int>{};
    final uniqueReportActivities = {
      for (final item in [...scheduledThisWeek, ...completedThisWeek]) item.id: item,
    }.values;
    for (final item in uniqueReportActivities) {
      categories[item.category] = (categories[item.category] ?? 0) + 1;
    }
    final categoryEntries = categories.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final bestDayIndex = dailyCounts.indexOf(dailyCounts.reduce((a, b) => a > b ? a : b));
    final bestDay = completedThisWeek.isEmpty ? 'Belum ada data' : dayNames[bestDayIndex];
    final mostActiveCategory = categoryEntries.isEmpty ? 'Belum ada data' : categoryEntries.first.key;

    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        const Text('Weekly Report', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
        const SizedBox(height: 5),
        Text(
          '${DateFormat('dd MMMM', 'id_ID').format(start)} – ${DateFormat('dd MMMM yyyy', 'id_ID').format(end.subtract(const Duration(days: 1)))}',
          style: const TextStyle(color: Color(0xff52525B)),
        ),
        const SizedBox(height: 16),
        Wrap(spacing: 10, runSpacing: 10, children: [
          _ReportStat(label: 'Selesai minggu ini', value: '${completedThisWeek.length}', color: waitOnMint),
          _ReportStat(label: 'Terjadwal minggu ini', value: '${scheduledThisWeek.length}', color: waitOnLavender),
          _ReportStat(label: 'Belum selesai', value: '$openThisWeek', color: const Color(0xffFDE68A)),
          _ReportStat(label: 'Terlambat saat ini', value: '$overdue', color: const Color(0xffFFB4AB)),
        ]),
        const SizedBox(height: 16),
        _ReportPanel(
          title: 'Penyelesaian per hari',
          child: Column(children: List.generate(7, (index) {
            final count = dailyCounts[index];
            final ratio = count / maxCount;
            return Padding(
              padding: const EdgeInsets.only(bottom: 11),
              child: Row(children: [
                SizedBox(width: 38, child: Text(dayNames[index], style: const TextStyle(fontWeight: FontWeight.w700))),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 13,
                      color: waitOnLavender,
                      backgroundColor: const Color(0xffEEEEEE),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(width: 22, child: Text('$count', textAlign: TextAlign.end)),
              ]),
            );
          })),
        ),
        _ReportPanel(
          title: 'Ringkasan minggu ini',
          child: Column(children: [
            _ReportLine(icon: Icons.emoji_events_outlined, label: 'Hari dengan penyelesaian terbanyak', value: bestDay),
            const Divider(height: 20),
            _ReportLine(icon: Icons.sell_outlined, label: 'Kategori paling aktif', value: mostActiveCategory),
            const Divider(height: 20),
            _ReportLine(icon: Icons.task_alt, label: 'Aktivitas selesai minggu ini', value: '${completedThisWeek.length} aktivitas'),
          ]),
        ),
        _ReportPanel(
          title: 'Aktivitas yang dijadwalkan minggu ini',
          child: scheduledThisWeek.isEmpty
              ? const Text('Belum ada aktivitas yang dijadwalkan pada minggu ini.')
              : Column(children: scheduledThisWeek.map((item) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(item.isDone ? Icons.check_circle : Icons.radio_button_unchecked,
                        color: item.isDone ? Colors.green : waitOnInk),
                    title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text('${item.category} • ${formatDateTime(item.scheduledAt)}'),
                  )).toList()),
        ),
        if (activities.isEmpty)
          const Text('Laporan akan terisi setelah kamu mulai mencatat aktivitas di WaitOn.'),
      ],
    );
  }
}

class _ReportStat extends StatelessWidget {
  const _ReportStat({required this.label, required this.value, required this.color});
  final String label;
  final String value;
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
            Container(width: 13, height: 13, decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: Border.all(color: waitOnInk))),
            const SizedBox(height: 10),
            Text(value, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
            Text(label, style: const TextStyle(fontSize: 11, color: Color(0xff52525B))),
          ]),
        ),
      );
}

class _ReportPanel extends StatelessWidget {
  const _ReportPanel({required this.title, required this.child});
  final String title;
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
          const SizedBox(height: 14),
          child,
        ]),
      );
}

class _ReportLine extends StatelessWidget {
  const _ReportLine({required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(icon),
        const SizedBox(width: 10),
        Expanded(child: Text(label)),
        const SizedBox(width: 8),
        Flexible(child: Text(value, textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w800))),
      ]);
}
