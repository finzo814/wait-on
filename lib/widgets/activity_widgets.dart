import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/notification_service.dart';
import '../data/waiton_models.dart';
import '../data/waiton_store.dart';

const Color waitOnInk = Color(0xff181818);
const Color waitOnYellow = Color(0xffFFDA45);
const Color waitOnLavender = Color(0xffC4B5FD);
const Color waitOnMint = Color(0xffB9E9B0);

String formatDateTime(DateTime? value) {
  if (value == null) return 'Belum dijadwalkan';
  return DateFormat('EEE, dd MMM yyyy • HH:mm', 'id_ID').format(value);
}

Future<DateTime?> pickDateTime(BuildContext context, DateTime? initial) async {
  final seed = initial ?? DateTime.now().add(const Duration(hours: 1));
  final date = await showDatePicker(
    context: context,
    initialDate: seed,
    firstDate: DateTime(2020),
    lastDate: DateTime(2100),
  );
  if (date == null || !context.mounted) return null;
  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(seed),
  );
  if (time == null) return null;
  return DateTime(date.year, date.month, date.day, time.hour, time.minute);
}

Future<ActivityItem?> showActivityEditor(
  BuildContext context,
  List<String> categories, {
  ActivityItem? existing,
  DateTime? initialDate,
}) async {
  final titleController = TextEditingController(text: existing?.title ?? '');
  final descriptionController = TextEditingController(text: existing?.description ?? '');
  var category = categories.contains(existing?.category)
      ? existing!.category
      : (categories.isNotEmpty ? categories.first : 'Pribadi');
  var priority = existing?.priority ?? 'Sedang';
  var recurrence = existing?.recurrence ?? 'Tidak berulang';
  DateTime? scheduledAt = existing?.scheduledAt ?? initialDate;
  DateTime? reminderAt = existing?.reminderAt;
  var reminderMode = existing?.reminderMode ?? 'Notifikasi';

  final result = await showDialog<ActivityItem>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setDialogState) => AlertDialog(
        title: Text(existing == null ? 'Tambah aktivitas' : 'Edit aktivitas'),
        scrollable: true,
        content: SizedBox(
          width: 440,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: titleController,
                autofocus: true,
                maxLength: 100,
                decoration: const InputDecoration(labelText: 'Nama aktivitas *'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: descriptionController,
                maxLines: 3,
                maxLength: 500,
                decoration: const InputDecoration(labelText: 'Catatan (opsional)'),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: category,
                decoration: const InputDecoration(labelText: 'Kategori'),
                items: categories
                    .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                    .toList(),
                onChanged: (value) => setDialogState(() => category = value ?? category),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: priority,
                decoration: const InputDecoration(labelText: 'Prioritas'),
                items: const ['Rendah', 'Sedang', 'Tinggi']
                    .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                    .toList(),
                onChanged: (value) => setDialogState(() => priority = value ?? priority),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await pickDateTime(dialogContext, scheduledAt);
                  if (picked != null) {
                    setDialogState(() {
                      scheduledAt = picked;
                      if (reminderAt != null && existing?.reminderAt == existing?.scheduledAt) {
                        reminderAt = picked;
                      }
                    });
                  }
                },
                icon: const Icon(Icons.calendar_month_outlined),
                label: Text(scheduledAt == null
                    ? 'Atur tanggal dan waktu'
                    : formatDateTime(scheduledAt)),
              ),
              if (scheduledAt != null)
                TextButton.icon(
                  onPressed: () => setDialogState(() {
                    scheduledAt = null;
                    reminderAt = null;
                    recurrence = 'Tidak berulang';
                  }),
                  icon: const Icon(Icons.clear),
                  label: const Text('Hapus jadwal'),
                ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: recurrence,
                decoration: const InputDecoration(labelText: 'Pengulangan aktivitas'),
                items: const [
                  'Tidak berulang',
                  'Setiap hari',
                  'Setiap minggu',
                  'Setiap bulan',
                ].map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
                onChanged: (value) => setDialogState(() => recurrence = value ?? recurrence),
              ),
              if (recurrence != 'Tidak berulang' && scheduledAt == null)
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Text(
                    'Aktivitas berulang memerlukan tanggal dan waktu.',
                    style: TextStyle(color: Colors.redAccent, fontSize: 12),
                  ),
                ),
              const SizedBox(height: 8),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('Aktifkan pengingat'),
                subtitle: Text(reminderAt == null
                    ? 'Tidak ada notifikasi yang dijadwalkan'
                    : formatDateTime(reminderAt)),
                value: reminderAt != null,
                onChanged: (enabled) async {
                  if (!enabled) {
                    setDialogState(() => reminderAt = null);
                    return;
                  }
                  final picked = await pickDateTime(dialogContext, scheduledAt ?? reminderAt);
                  if (picked != null) setDialogState(() => reminderAt = picked);
                },
              ),
              if (reminderAt != null)
                TextButton.icon(
                  onPressed: () async {
                    final picked = await pickDateTime(dialogContext, reminderAt);
                    if (picked != null) setDialogState(() => reminderAt = picked);
                  },
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: const Text('Ubah waktu pengingat'),
                ),
              if (reminderAt != null) ...[
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: reminderMode,
                  decoration: const InputDecoration(
                    labelText: 'Jenis pengingat',
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'Notifikasi',
                      child: Text('Notifikasi biasa'),
                    ),
                    DropdownMenuItem(
                      value: 'Alarm',
                      child: Text('Alarm penuh'),
                    ),
                  ],
                  onChanged: (value) async {
                    if (value == null) return;
                    if (value == 'Alarm') {
                      final granted =
                          await NotificationService.requestAlarmPermission();
                      if (!granted) {
                        setDialogState(() => reminderMode = 'Notifikasi');
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Izin Alarms & reminders belum diberikan. '
                                'Aktifkan izin tersebut, lalu pilih Alarm penuh kembali.',
                              ),
                            ),
                          );
                        }
                        return;
                      }
                    }
                    setDialogState(() => reminderMode = value);
                  },
                ),
                if (reminderMode == 'Alarm')
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Text(
                      'Alarm berulang sampai dimatikan. Pada Android tersedia tombol tunda 5 menit.',
                      style: TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                  ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              final title = titleController.text.trim();
              if (title.isEmpty) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  const SnackBar(content: Text('Nama aktivitas wajib diisi.')),
                );
                return;
              }
              if (recurrence != 'Tidak berulang' && scheduledAt == null) return;
              Navigator.pop(
                dialogContext,
                ActivityItem(
                  id: existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
                  title: title,
                  description: descriptionController.text.trim(),
                  category: category,
                  priority: priority,
                  status: existing?.status ?? 'Belum Mulai',
                  scheduledAt: scheduledAt,
                  reminderAt: reminderAt,
                  reminderMode: reminderMode,
                  completedAt: existing?.completedAt,
                  createdAt: existing?.createdAt ?? DateTime.now(),
                  recurrence: recurrence,
                  seriesId: existing?.seriesId,
                  goalId: existing?.goalId,
                  subtasks: existing?.subtasks ?? const [],
                ),
              );
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    ),
  );

  titleController.dispose();
  descriptionController.dispose();
  return result;
}

class ActivityCard extends StatelessWidget {
  const ActivityCard({
    super.key,
    required this.activity,
    required this.onToggle,
    required this.onOpen,
  });

  final ActivityItem activity;
  final VoidCallback onToggle;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final overdue = !activity.isDone &&
        activity.scheduledAt != null &&
        activity.scheduledAt!.isBefore(DateTime.now());
    final color = activity.isDone
        ? waitOnMint
        : overdue
            ? const Color(0xffFFB4AB)
            : Colors.white;
    return Container(
      margin: const EdgeInsets.only(bottom: 10, right: 3),
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: waitOnInk, width: 1.5),
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: waitOnInk, offset: Offset(3, 3))],
      ),
      child: ListTile(
        onTap: onOpen,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        leading: Checkbox(
          value: activity.isDone,
          onChanged: (_) => onToggle(),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        ),
        title: Text(
          activity.title,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            decoration: activity.isDone ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _MiniTag(label: activity.category, color: waitOnLavender),
              _MiniTag(label: activity.priority, color: const Color(0xffFDE68A)),
              if (activity.scheduledAt != null)
                Text(
                  DateFormat('dd MMM • HH:mm', 'id_ID').format(activity.scheduledAt!),
                  style: const TextStyle(fontSize: 11, color: Colors.black87),
                ),
              if (activity.reminderAt != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      activity.reminderMode == 'Alarm'
                          ? Icons.alarm_rounded
                          : Icons.notifications_active_outlined,
                      size: 13,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      activity.reminderMode == 'Alarm' ? 'Alarm' : 'Pengingat',
                      style: const TextStyle(fontSize: 11),
                    ),
                  ],
                ),
              if (overdue)
                const Text(
                  'Terlambat',
                  style: TextStyle(fontSize: 11, color: Colors.red, fontWeight: FontWeight.bold),
                ),
              if (activity.recurrence != 'Tidak berulang')
                const Icon(Icons.repeat, size: 13),
              if (activity.subtasks.isNotEmpty)
                Text(
                  '${activity.subtasks.where((item) => item.isDone).length}/${activity.subtasks.length} langkah',
                  style: const TextStyle(fontSize: 11),
                ),
            ],
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

class _MiniTag extends StatelessWidget {
  const _MiniTag({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: color,
          border: Border.all(color: waitOnInk, width: 0.8),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
      );
}

Future<void> showActivityDetails(
  BuildContext context,
  ActivityItem activity,
  WaitOnStore store,
) async {
  final addSubtaskController = TextEditingController();
  final action = await showDialog<String>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setDialogState) {
        final current = store.activities.firstWhere(
          (item) => item.id == activity.id,
          orElse: () => activity,
        );
        return AlertDialog(
          title: Text(current.title),
          scrollable: true,
          content: SizedBox(
            width: 430,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(current.description.isEmpty ? 'Tidak ada catatan.' : current.description),
                const SizedBox(height: 12),
                Text('Kategori: ${current.category}'),
                Text('Prioritas: ${current.priority}'),
                Row(children: [
                  const Text('Status: '),
                  const SizedBox(width: 8),
                  DropdownButton<String>(
                    value: current.status,
                    items: const ['Belum Mulai', 'Dalam Proses', 'Selesai']
                        .map((value) => DropdownMenuItem(value: value, child: Text(value)))
                        .toList(),
                    onChanged: (value) async {
                      if (value == null || value == current.status) return;
                      if (value == 'Selesai' && !current.isDone) {
                        await store.toggleActivity(current);
                      } else {
                        await store.updateActivity(current.copyWith(
                          status: value,
                          clearCompletedAt: value != 'Selesai',
                        ));
                      }
                      setDialogState(() {});
                    },
                  ),
                ]),
                Text('Jadwal: ${formatDateTime(current.scheduledAt)}'),
                if (current.reminderAt != null)
                  Text('Pengingat: ${formatDateTime(current.reminderAt)}'),
                if (current.recurrence != 'Tidak berulang')
                  Text('Pengulangan: ${current.recurrence}'),
                const Divider(height: 26),
                const Text('Langkah kecil / Subtask', style: TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                if (current.subtasks.isEmpty)
                  const Text('Belum ada langkah. Pecah aktivitas besar menjadi langkah kecil.'),
                ...current.subtasks.map((subtask) => CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      value: subtask.isDone,
                      title: Text(
                        subtask.title,
                        style: TextStyle(
                          decoration: subtask.isDone ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      onChanged: (value) async {
                        final updated = current.subtasks
                            .map((item) => item.id == subtask.id
                                ? item.copyWith(isDone: value ?? false)
                                : item)
                            .toList();
                        await store.updateActivity(current.copyWith(subtasks: updated));
                        setDialogState(() {});
                      },
                      secondary: IconButton(
                        tooltip: 'Hapus langkah',
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () async {
                          final updated = current.subtasks
                              .where((item) => item.id != subtask.id)
                              .toList();
                          await store.updateActivity(current.copyWith(subtasks: updated));
                          setDialogState(() {});
                        },
                      ),
                    )),
                const SizedBox(height: 8),
                TextField(
                  controller: addSubtaskController,
                  decoration: InputDecoration(
                    labelText: 'Tambah langkah',
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed: () async {
                        final value = addSubtaskController.text.trim();
                        if (value.isEmpty) return;
                        final updated = [
                          ...current.subtasks,
                          SubtaskItem(
                            id: DateTime.now().microsecondsSinceEpoch.toString(),
                            title: value,
                          ),
                        ];
                        await store.updateActivity(current.copyWith(subtasks: updated));
                        addSubtaskController.clear();
                        setDialogState(() {});
                      },
                    ),
                  ),
                  onSubmitted: (value) async {
                    final text = value.trim();
                    if (text.isEmpty) return;
                    final updated = [
                      ...current.subtasks,
                      SubtaskItem(
                        id: DateTime.now().microsecondsSinceEpoch.toString(),
                        title: text,
                      ),
                    ];
                    await store.updateActivity(current.copyWith(subtasks: updated));
                    addSubtaskController.clear();
                    setDialogState(() {});
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, 'delete'),
              child: const Text('Hapus', style: TextStyle(color: Colors.red)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, 'edit'),
              child: const Text('Edit'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, 'close'),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    ),
  );
  addSubtaskController.dispose();

  if (!context.mounted) return;
  if (action == 'edit') {
    final current = store.activities.firstWhere(
      (item) => item.id == activity.id,
      orElse: () => activity,
    );
    final updated = await showActivityEditor(context, store.categories, existing: current);
    if (updated != null) await store.updateActivity(updated);
  } else if (action == 'delete') {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus aktivitas?'),
        content: Text('Aktivitas "${activity.title}" akan dihapus.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Hapus')),
        ],
      ),
    );
    if (confirm == true) await store.deleteActivity(activity.id);
  }
}
