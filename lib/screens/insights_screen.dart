import 'package:flutter/material.dart';

import '../analytics_dashboard/focus_dashboard.dart';
import '../analytics_dashboard/weekly_report.dart';
import '../data/waiton_store.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key, required this.store});
  final WaitOnStore store;

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  int selected = 0;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) => Column(children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            ChoiceChip(
              label: const Text('Focus Dashboard'),
              selected: selected == 0,
              onSelected: (_) => setState(() => selected = 0),
              selectedColor: const Color(0xffFFDA45),
            ),
            const SizedBox(width: 8),
            ChoiceChip(
              label: const Text('Weekly Report'),
              selected: selected == 1,
              onSelected: (_) => setState(() => selected = 1),
              selectedColor: const Color(0xffFFDA45),
            ),
          ]),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: selected == 0
              ? FocusDashboard(activities: widget.store.activities, habits: widget.store.habits)
              : WeeklyReport(activities: widget.store.activities),
        ),
      ]),
    );
  }
}
