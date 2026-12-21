import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'data/waiton_models.dart';
import 'data/waiton_store.dart';
import 'widgets/activity_widgets.dart';

class CalendarPlanner extends StatefulWidget {
  const CalendarPlanner({super.key, required this.store});

  final WaitOnStore store;

  @override
  State<CalendarPlanner> createState() => _CalendarPlannerState();
}

class _CalendarPlannerState extends State<CalendarPlanner> {
  DateTime selectedDate = DateTime.now();
  DateTime visibleMonth = DateTime(DateTime.now().year, DateTime.now().month);

  bool _sameDay(DateTime first, DateTime second) =>
      first.year == second.year && first.month == second.month && first.day == second.day;

  List<ActivityItem> activitiesForDay(DateTime day) {
    final items = widget.store.activities.where((activity) {
      final date = activity.scheduledAt;
      return date != null && _sameDay(date, day);
    }).toList();
    items.sort((a, b) => a.scheduledAt!.compareTo(b.scheduledAt!));
    return items;
  }

  void _changeMonth(int amount) {
    setState(() {
      visibleMonth = DateTime(visibleMonth.year, visibleMonth.month + amount);
      selectedDate = DateTime(visibleMonth.year, visibleMonth.month, 1);
    });
  }

  Future<void> _addActivity() async {
    final initial = DateTime(selectedDate.year, selectedDate.month, selectedDate.day, 9);
    final activity = await showActivityEditor(
      context,
      widget.store.categories,
      initialDate: initial,
    );
    if (activity != null) await widget.store.addActivity(activity);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final firstDay = DateTime(visibleMonth.year, visibleMonth.month, 1);
        final offset = firstDay.weekday - 1;
        final dayCount = DateTime(visibleMonth.year, visibleMonth.month + 1, 0).day;
        final selectedActivities = activitiesForDay(selectedDate);

        return ListView(
          padding: const EdgeInsets.only(bottom: 28),
          children: [
            const Text('Calendar Planner', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
            const SizedBox(height: 5),
            const Text('Atur jadwal dan lihat aktivitas berdasarkan tanggal.', style: TextStyle(color: Color(0xff52525B))),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: waitOnInk, width: 1.5),
                borderRadius: BorderRadius.circular(13),
                boxShadow: const [BoxShadow(color: waitOnInk, offset: Offset(3, 3))],
              ),
              child: Column(children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  IconButton(onPressed: () => _changeMonth(-1), icon: const Icon(Icons.chevron_left)),
                  Text(DateFormat('MMMM yyyy', 'id_ID').format(visibleMonth), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                  IconButton(onPressed: () => _changeMonth(1), icon: const Icon(Icons.chevron_right)),
                ]),
                const SizedBox(height: 8),
                Row(
                  children: ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min']
                      .map((label) => Expanded(
                            child: Center(child: Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800))),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 8),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 42,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    childAspectRatio: 1.05,
                    crossAxisSpacing: 4,
                    mainAxisSpacing: 4,
                  ),
                  itemBuilder: (context, index) {
                    final dayNumber = index - offset + 1;
                    if (dayNumber < 1 || dayNumber > dayCount) return const SizedBox.shrink();
                    final day = DateTime(visibleMonth.year, visibleMonth.month, dayNumber);
                    final isSelected = _sameDay(day, selectedDate);
                    final isToday = _sameDay(day, DateTime.now());
                    final hasActivities = activitiesForDay(day).isNotEmpty;
                    return InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => setState(() => selectedDate = day),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected ? waitOnLavender : (isToday ? const Color(0xffFDE68A) : Colors.white),
                          border: Border.all(color: isSelected || isToday ? waitOnInk : const Color(0xffE4E4E7), width: isSelected ? 2 : 1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Text('$dayNumber', style: TextStyle(fontWeight: isSelected || isToday ? FontWeight.w900 : FontWeight.w500)),
                          const SizedBox(height: 3),
                          if (hasActivities)
                            Container(width: 6, height: 6, decoration: const BoxDecoration(color: waitOnInk, shape: BoxShape.circle)),
                        ]),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                const Row(children: [
                  Icon(Icons.circle, size: 8),
                  SizedBox(width: 6),
                  Text('Ada aktivitas terjadwal', style: TextStyle(fontSize: 11, color: Color(0xff52525B))),
                  SizedBox(width: 14),
                  Icon(Icons.circle, size: 8, color: Color(0xffFDE68A)),
                  SizedBox(width: 6),
                  Text('Hari ini', style: TextStyle(fontSize: 11, color: Color(0xff52525B))),
                ]),
              ]),
            ),
            const SizedBox(height: 22),
            Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(selectedDate), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                  Text('${selectedActivities.length} aktivitas terjadwal', style: const TextStyle(color: Color(0xff52525B), fontSize: 12)),
                ]),
              ),
              FilledButton.icon(onPressed: _addActivity, icon: const Icon(Icons.add), label: const Text('Tambah')),
            ]),
            const SizedBox(height: 12),
            if (selectedActivities.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(color: Colors.white, border: Border.all(color: waitOnInk, width: 1.5), borderRadius: BorderRadius.circular(12)),
                child: const Column(children: [
                  Icon(Icons.event_available, size: 36),
                  SizedBox(height: 8),
                  Text('Belum ada aktivitas pada tanggal ini.'),
                ]),
              )
            else
              ...selectedActivities.map((activity) => ActivityCard(
                    activity: activity,
                    onToggle: () => widget.store.toggleActivity(activity),
                    onOpen: () => showActivityDetails(context, activity, widget.store),
                  )),
            const SizedBox(height: 8),
            const Text(
              'Aktivitas berulang akan membuat jadwal berikutnya saat aktivitas saat ini ditandai selesai.',
              style: TextStyle(fontSize: 11, color: Color(0xff52525B)),
            ),
          ],
        );
      },
    );
  }
}
