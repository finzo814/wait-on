import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../analytics_dashboard/activity_tagging.dart';
import '../data/waiton_models.dart';
import '../data/waiton_store.dart';
import '../widgets/activity_widgets.dart';
import '../smart_capture.dart';

class ActivitiesScreen extends StatefulWidget {
  const ActivitiesScreen({super.key, required this.store});
  final WaitOnStore store;

  @override
  State<ActivitiesScreen> createState() => _ActivitiesScreenState();
}

class _ActivitiesScreenState extends State<ActivitiesScreen> {
  int section = 0;
  String query = '';
  String statusFilter = 'Semua';
  String categoryFilter = 'Semua';
  final searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> _addActivity() async {
    final activity = await showActivityEditor(context, widget.store.categories);
    if (activity != null) await widget.store.addActivity(activity);
  }

  Future<void> _openSmartCapture() async {
    final captured = await Navigator.of(context).push<List<CapturedTask>>(
      MaterialPageRoute(builder: (_) => const SmartCapturePage()),
    );
    if (captured == null || captured.isEmpty) return;
    for (final item in captured) {
      if (item.title.trim().isEmpty) continue;
      await widget.store.addActivity(ActivityItem(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: item.title.trim(),
        description: item.description,
        category: widget.store.categories.contains('Pribadi') ? 'Pribadi' : widget.store.categories.first,
        scheduledAt: item.date,
        createdAt: DateTime.now(),
      ));
    }
  }

  Future<void> _editHabit([HabitItem? existing]) async {
    final controller = TextEditingController(text: existing?.title ?? '');
    final description = TextEditingController(text: existing?.description ?? '');
    var category = widget.store.categories.contains(existing?.category)
        ? existing!.category
        : widget.store.categories.first;
    var days = List<int>.from(existing?.daysOfWeek ?? const [1, 2, 3, 4, 5, 6, 7]);
    const dayLabels = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

    final result = await showDialog<HabitItem>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, update) => AlertDialog(
          title: Text(existing == null ? 'Buat kebiasaan' : 'Edit kebiasaan'),
          scrollable: true,
          content: SizedBox(
            width: 420,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: controller, autofocus: true, decoration: const InputDecoration(labelText: 'Nama kebiasaan *')),
              const SizedBox(height: 10),
              TextField(controller: description, maxLines: 2, decoration: const InputDecoration(labelText: 'Catatan (opsional)')),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: category,
                decoration: const InputDecoration(labelText: 'Kategori'),
                items: widget.store.categories.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
                onChanged: (value) => update(() => category = value ?? category),
              ),
              const SizedBox(height: 14),
              const Align(alignment: Alignment.centerLeft, child: Text('Hari pengingat kebiasaan', style: TextStyle(fontWeight: FontWeight.w800))),
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 6, children: List.generate(7, (index) {
                final value = index + 1;
                return FilterChip(
                  label: Text(dayLabels[index]),
                  selected: days.contains(value),
                  onSelected: (selected) => update(() {
                    if (selected) {
                      days.add(value);
                    } else {
                      days.remove(value);
                    }
                    days.sort();
                  }),
                );
              })),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Batal')),
            FilledButton(
              onPressed: () {
                if (controller.text.trim().isEmpty || days.isEmpty) return;
                Navigator.pop(dialogContext, HabitItem(
                  id: existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
                  title: controller.text.trim(),
                  description: description.text.trim(),
                  category: category,
                  daysOfWeek: days,
                  completedDates: existing?.completedDates ?? const [],
                  createdAt: existing?.createdAt ?? DateTime.now(),
                ));
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    description.dispose();
    if (result == null) return;
    if (existing == null) {
      await widget.store.addHabit(result);
    } else {
      await widget.store.updateHabit(result);
    }
  }

  Future<void> _deleteHabit(HabitItem habit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus kebiasaan?'),
        content: Text('Riwayat check-in untuk "${habit.title}" juga akan dihapus dari perangkat ini.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Hapus')),
        ],
      ),
    );
    if (confirmed == true) await widget.store.deleteHabit(habit.id);
  }

  Future<void> _editGoal([GoalItem? existing]) async {
    final title = TextEditingController(text: existing?.title ?? '');
    final description = TextEditingController(text: existing?.description ?? '');
    final current = TextEditingController(text: '${existing?.currentValue ?? 0}');
    final target = TextEditingController(text: '${existing?.targetValue ?? 1}');
    final unit = TextEditingController(text: existing?.unit ?? '');
    var category = widget.store.categories.contains(existing?.category)
        ? existing!.category
        : widget.store.categories.first;
    DateTime? dueDate = existing?.dueDate;

    final result = await showDialog<GoalItem>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, update) => AlertDialog(
          title: Text(existing == null ? 'Buat tujuan' : 'Edit tujuan'),
          scrollable: true,
          content: SizedBox(
            width: 420,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: title, autofocus: true, decoration: const InputDecoration(labelText: 'Nama tujuan *')),
              const SizedBox(height: 8),
              TextField(controller: description, maxLines: 2, decoration: const InputDecoration(labelText: 'Deskripsi')),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: category,
                decoration: const InputDecoration(labelText: 'Kategori'),
                items: widget.store.categories.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
                onChanged: (value) => update(() => category = value ?? category),
              ),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: TextField(controller: current, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Progres saat ini'))),
                const SizedBox(width: 10),
                Expanded(child: TextField(controller: target, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Target'))),
              ]),
              const SizedBox(height: 8),
              TextField(controller: unit, decoration: const InputDecoration(labelText: 'Satuan (contoh: buku, km, rupiah)')),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () async {
                  final selected = await showDatePicker(
                    context: dialogContext,
                    initialDate: dueDate ?? DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );
                  if (selected != null) update(() => dueDate = selected);
                },
                icon: const Icon(Icons.event),
                label: Text(dueDate == null ? 'Pilih tenggat (opsional)' : DateFormat('dd MMM yyyy', 'id_ID').format(dueDate!)),
              ),
              if (dueDate != null)
                TextButton(onPressed: () => update(() => dueDate = null), child: const Text('Hapus tenggat')),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Batal')),
            FilledButton(
              onPressed: () {
                final currentValue = double.tryParse(current.text.replaceAll(',', '.'));
                final targetValue = double.tryParse(target.text.replaceAll(',', '.'));
                if (title.text.trim().isEmpty || currentValue == null || currentValue < 0 || targetValue == null || targetValue <= 0) return;
                Navigator.pop(dialogContext, GoalItem(
                  id: existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
                  title: title.text.trim(),
                  description: description.text.trim(),
                  category: category,
                  currentValue: currentValue,
                  targetValue: targetValue,
                  unit: unit.text.trim(),
                  dueDate: dueDate,
                  createdAt: existing?.createdAt ?? DateTime.now(),
                ));
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    title.dispose();
    description.dispose();
    current.dispose();
    target.dispose();
    unit.dispose();
    if (result == null) return;
    if (existing == null) {
      await widget.store.addGoal(result);
    } else {
      await widget.store.updateGoal(result);
    }
  }

  Future<void> _addGoalActivity(GoalItem goal) async {
    final activity = await showActivityEditor(context, widget.store.categories);
    if (activity != null) {
      await widget.store.addActivity(activity.copyWith(goalId: goal.id));
    }
  }

  Future<void> _deleteGoal(GoalItem goal) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus tujuan?'),
        content: Text('Tujuan "${goal.title}" akan dihapus.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Hapus')),
        ],
      ),
    );
    if (confirmed == true) await widget.store.deleteGoal(goal.id);
  }

  Widget _activitySection() {
    final effectiveCategoryFilter = widget.store.categories.contains(categoryFilter) ? categoryFilter : 'Semua';
    final filtered = widget.store.activities.where((activity) {
      final matchesQuery = query.isEmpty ||
          activity.title.toLowerCase().contains(query.toLowerCase()) ||
          activity.description.toLowerCase().contains(query.toLowerCase()) ||
          activity.category.toLowerCase().contains(query.toLowerCase());
      final matchesStatus = statusFilter == 'Semua' || activity.status == statusFilter;
      final matchesCategory = effectiveCategoryFilter == 'Semua' || activity.category == effectiveCategoryFilter;
      return matchesQuery && matchesStatus && matchesCategory;
    }).toList()
      ..sort((a, b) {
        if (a.scheduledAt == null && b.scheduledAt == null) return a.title.compareTo(b.title);
        if (a.scheduledAt == null) return 1;
        if (b.scheduledAt == null) return -1;
        return a.scheduledAt!.compareTo(b.scheduledAt!);
      });

    return ListView(padding: const EdgeInsets.only(top: 12, bottom: 28), children: [
      TextField(
        controller: searchController,
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search),
          hintText: 'Cari aktivitas, catatan, atau kategori',
          suffixIcon: query.isEmpty ? null : IconButton(icon: const Icon(Icons.clear), onPressed: () { searchController.clear(); setState(() => query = ''); }),
        ),
        onChanged: (value) => setState(() => query = value),
      ),
      const SizedBox(height: 10),
      Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton.icon(
          onPressed: _openSmartCapture,
          icon: const Icon(Icons.mic_none),
          label: const Text('Input suara / kamera'),
        ),
      ),
      const SizedBox(height: 6),
      Wrap(spacing: 8, runSpacing: 8, children: [
        DropdownButton<String>(
          value: statusFilter,
          items: ['Semua', 'Belum Mulai', 'Dalam Proses', 'Selesai'].map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
          onChanged: (value) => setState(() => statusFilter = value ?? 'Semua'),
        ),
        DropdownButton<String>(
          value: effectiveCategoryFilter,
          items: ['Semua', ...widget.store.categories].map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
          onChanged: (value) => setState(() => categoryFilter = value ?? 'Semua'),
        ),
        OutlinedButton.icon(
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ActivityTagging(store: widget.store))),
          icon: const Icon(Icons.sell_outlined),
          label: const Text('Kategori'),
        ),
      ]),
      const SizedBox(height: 8),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('${filtered.length} aktivitas', style: const TextStyle(fontWeight: FontWeight.w800)),
        FilledButton.icon(onPressed: _addActivity, icon: const Icon(Icons.add), label: const Text('Tambah')),
      ]),
      const SizedBox(height: 10),
      if (filtered.isEmpty)
        const _EmptyState(icon: Icons.inbox_outlined, title: 'Belum ada aktivitas', subtitle: 'Tambahkan aktivitas atau ubah filter pencarian.'),
      ...filtered.map((activity) => ActivityCard(
            activity: activity,
            onToggle: () => widget.store.toggleActivity(activity),
            onOpen: () => showActivityDetails(context, activity, widget.store),
          )),
    ]);
  }

  Widget _habitSection() {
    final today = DateTime.now();
    final dueHabits = widget.store.habits.where((habit) => habit.isScheduledOn(today)).toList();
    return ListView(padding: const EdgeInsets.only(top: 12, bottom: 28), children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        const Expanded(child: Text('Bangun rutinitas kecil yang konsisten.', style: TextStyle(color: Color(0xff52525B)))),
        FilledButton.icon(onPressed: () => _editHabit(), icon: const Icon(Icons.add), label: const Text('Tambah')),
      ]),
      const SizedBox(height: 12),
      if (dueHabits.isEmpty)
        const _EmptyState(icon: Icons.repeat, title: 'Belum ada kebiasaan', subtitle: 'Buat kebiasaan dan tentukan hari pelaksanaannya.'),
      ...widget.store.habits.map((habit) {
        final doneToday = habit.isDoneOn(today);
        return Card(
          child: ListTile(
            leading: Checkbox(
              value: doneToday,
              onChanged: habit.isScheduledOn(today) ? (_) => widget.store.toggleHabitToday(habit) : null,
            ),
            title: Text(habit.title, style: const TextStyle(fontWeight: FontWeight.w800, decoration: TextDecoration.none)),
            subtitle: Text(habit.isScheduledOn(today)
                ? '${habit.category} • ${habit.completionsLastSevenDays}/${habit.scheduledDaysLastSevenDays} check-in minggu ini • ${habit.currentStreak} hari beruntun'
                : '${habit.category} • Tidak dijadwalkan hari ini • streak ${habit.currentStreak} hari'),
            trailing: PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') _editHabit(habit);
                if (value == 'delete') _deleteHabit(habit);
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(value: 'delete', child: Text('Hapus')),
              ],
            ),
          ),
        );
      }),
      if (widget.store.habits.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text('${dueHabits.length} kebiasaan dijadwalkan untuk hari ini.', style: const TextStyle(fontSize: 12, color: Color(0xff52525B))),
        ),
    ]);
  }

  Widget _goalSection() => ListView(padding: const EdgeInsets.only(top: 12, bottom: 28), children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Expanded(child: Text('Pantau tujuan dan kemajuan yang ingin dicapai.', style: TextStyle(color: Color(0xff52525B)))),
          FilledButton.icon(onPressed: () => _editGoal(), icon: const Icon(Icons.add), label: const Text('Tambah')),
        ]),
        const SizedBox(height: 12),
        if (widget.store.goals.isEmpty)
          const _EmptyState(icon: Icons.flag_outlined, title: 'Belum ada tujuan', subtitle: 'Tambahkan target pribadi, pekerjaan, kesehatan, atau keuangan.'),
        ...widget.store.goals.map((goal) => Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text(goal.title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16))),
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') _editGoal(goal);
                        if (value == 'delete') _deleteGoal(goal);
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'edit', child: Text('Edit')),
                        PopupMenuItem(value: 'delete', child: Text('Hapus')),
                      ],
                    ),
                  ]),
                  if (goal.description.isNotEmpty) Text(goal.description),
                  const SizedBox(height: 8),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text('${goal.category}${goal.dueDate == null ? '' : ' • Tenggat ${DateFormat('dd MMM yyyy', 'id_ID').format(goal.dueDate!)}'}', style: const TextStyle(fontSize: 11, color: Color(0xff52525B))),
                    Text('${(goal.progress * 100).round()}%', style: const TextStyle(fontWeight: FontWeight.w900)),
                  ]),
                  const SizedBox(height: 7),
                  LinearProgressIndicator(value: goal.progress, minHeight: 10, color: waitOnLavender, backgroundColor: const Color(0xffEEEEEE)),
                  const SizedBox(height: 8),
                  Row(children: [
                    Expanded(child: Text('${goal.currentValue.toStringAsFixed(1)} / ${goal.targetValue.toStringAsFixed(1)} ${goal.unit}', style: const TextStyle(fontWeight: FontWeight.w700))),
                    TextButton.icon(
                      onPressed: () => _editGoal(goal),
                      icon: const Icon(Icons.trending_up, size: 18),
                      label: const Text('Perbarui progres'),
                    ),
                  ]),
                  TextButton.icon(
                    onPressed: () => _addGoalActivity(goal),
                    icon: const Icon(Icons.add_task, size: 18),
                    label: Text('Tambah aktivitas pendukung (${widget.store.activities.where((item) => item.goalId == goal.id && item.isDone).length}/${widget.store.activities.where((item) => item.goalId == goal.id).length} selesai)'),
                  ),
                  if (goal.isComplete) const Text('Target tercapai!', style: TextStyle(color: Colors.green, fontWeight: FontWeight.w800)),
                ]),
              ),
            )),
      ]);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) => Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(2, 4, 2, 0),
          child: Row(children: [
            const Expanded(child: Text('Kelola aktivitas, kebiasaan, dan tujuan.', style: TextStyle(color: Color(0xff52525B)))),
            IconButton(
              tooltip: 'Kelola kategori',
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ActivityTagging(store: widget.store))),
              icon: const Icon(Icons.sell_outlined),
            ),
          ]),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            _SectionChip(label: 'Aktivitas', selected: section == 0, onTap: () => setState(() => section = 0)),
            _SectionChip(label: 'Kebiasaan', selected: section == 1, onTap: () => setState(() => section = 1)),
            _SectionChip(label: 'Goals & Target', selected: section == 2, onTap: () => setState(() => section = 2)),
          ]),
        ),
        const SizedBox(height: 6),
        Expanded(child: section == 0 ? _activitySection() : section == 1 ? _habitSection() : _goalSection()),
      ]),
    );
  }
}

class _SectionChip extends StatelessWidget {
  const _SectionChip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 7),
        child: ChoiceChip(
          label: Text(label),
          selected: selected,
          onSelected: (_) => onTap(),
          selectedColor: waitOnYellow,
          side: const BorderSide(color: waitOnInk, width: 1.3),
        ),
      );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.title, required this.subtitle});
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: Colors.white, border: Border.all(color: waitOnInk, width: 1.3), borderRadius: BorderRadius.circular(12)),
        child: Column(children: [
          Icon(icon, size: 34),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xff52525B), fontSize: 12)),
        ]),
      );
}
