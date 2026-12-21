import 'package:flutter/material.dart';

import '../data/waiton_store.dart';

class ActivityTagging extends StatelessWidget {
  const ActivityTagging({super.key, required this.store});

  final WaitOnStore store;

  Future<void> _editCategory(BuildContext context, {String? existing}) async {
    final controller = TextEditingController(text: existing ?? '');
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(existing == null ? 'Tambah kategori' : 'Ubah kategori'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 35,
          decoration: const InputDecoration(labelText: 'Nama kategori'),
          onSubmitted: (value) => Navigator.pop(dialogContext, value.trim()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Batal')),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result == null || result.trim().isEmpty) return;

    final success = existing == null
        ? await store.addCategory(result)
        : await store.renameCategory(existing, result);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success
            ? 'Kategori berhasil disimpan.'
            : 'Nama kategori kosong atau sudah digunakan.'),
      ),
    );
  }

  Future<void> _deleteCategory(BuildContext context, String category) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus kategori?'),
        content: Text(
          'Kategori "$category" akan dihapus. Aktivitas, kebiasaan, dan tujuan yang menggunakan kategori ini akan dipindahkan ke Lainnya.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Hapus')),
        ],
      ),
    );
    if (confirm == true) await store.deleteCategory(category);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kategori Aktivitas')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editCategory(context),
        icon: const Icon(Icons.add),
        label: const Text('Kategori baru'),
      ),
      body: AnimatedBuilder(
        animation: store,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const Text(
              'Atur kategori sesuai kegiatan sehari-hari. Kategori yang dibuat di sini akan tersedia saat menambah aktivitas, kebiasaan, dan tujuan.',
              style: TextStyle(color: Color(0xff52525B)),
            ),
            const SizedBox(height: 16),
            ...store.categories.map((category) => Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xffC4B5FD),
                      child: Icon(Icons.sell_outlined, color: Color(0xff181818)),
                    ),
                    title: Text(category, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(
                      '${store.activities.where((e) => e.category == category).length} aktivitas • '
                      '${store.habits.where((e) => e.category == category).length} kebiasaan • '
                      '${store.goals.where((e) => e.category == category).length} tujuan',
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') _editCategory(context, existing: category);
                        if (value == 'delete') _deleteCategory(context, category);
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(value: 'edit', child: Text('Ubah nama')),
                        PopupMenuItem(
                          value: 'delete',
                          enabled: category != 'Lainnya',
                          child: const Text('Hapus'),
                        ),
                      ],
                    ),
                  ),
                )),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}
