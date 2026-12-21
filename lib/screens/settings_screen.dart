import 'package:flutter/material.dart';

import '../analytics_dashboard/activity_tagging.dart';
import '../data/waiton_store.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.store});
  final WaitOnStore store;

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          const Text('Pengaturan', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
          const SizedBox(height: 5),
          const Text('Atur pengalaman menggunakan WaitOn.', style: TextStyle(color: Color(0xff52525B))),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const CircleAvatar(backgroundColor: Color(0xffC4B5FD), child: Icon(Icons.sell_outlined, color: Color(0xff181818))),
              title: const Text('Kategori aktivitas', style: TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text('${store.categories.length} kategori tersedia untuk aktivitas, kebiasaan, dan tujuan.'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ActivityTagging(store: store))),
            ),
          ),
          const Card(
            child: ListTile(
              leading: CircleAvatar(backgroundColor: Color(0xffB9E9B0), child: Icon(Icons.notifications_active_outlined, color: Color(0xff181818))),
              title: Text('Smart Reminder', style: TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text('Pengingat lokal dijadwalkan saat kamu mengaktifkan pengingat pada sebuah aktivitas. Ketersediaan bergantung pada izin perangkat.'),
            ),
          ),
          const Card(
            child: ListTile(
              leading: CircleAvatar(backgroundColor: Color(0xffFDE68A), child: Icon(Icons.storage_outlined, color: Color(0xff181818))),
              title: Text('Penyimpanan data', style: TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text('Data WaitOn disimpan secara lokal pada perangkat menggunakan SharedPreferences. Fitur sinkronisasi cloud belum disediakan.'),
            ),
          ),
          const Card(
            child: ListTile(
              leading: CircleAvatar(backgroundColor: Color(0xffE5E7EB), child: Icon(Icons.info_outline, color: Color(0xff181818))),
              title: Text('Tentang WaitOn', style: TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text('All-in-One Life Management untuk mengelola aktivitas, kebiasaan, tujuan, dan perkembangan pribadi.'),
            ),
          ),
        ],
      );
}
