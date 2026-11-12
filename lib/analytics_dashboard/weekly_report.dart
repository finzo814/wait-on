import 'package:flutter/material.dart';

class WeeklyReport extends StatelessWidget {
  const WeeklyReport({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tren & Laporan Mingguan')),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const Text(
            'Ringkasan Produktivitas Anda', 
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.trending_up, color: Colors.green, size: 36),
              title: const Text('Puncak Produktivitas (Peak Hours)'),
              subtitle: const Text('Rabu, 10:00 - 14:00 (Fokus Tinggi)'),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 36),
              title: const Text('Peringatan Keseimbangan (Burnout)'),
              subtitle: const Text('Terdeteksi sesi koding 4 jam tanpa henti pada hari Selasa. Jangan lupa atur jeda waktu.'),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.check_circle_outline, color: Colors.blue, size: 36),
              title: const Text('Total Waktu Tunggu Dimanfaatkan'),
              subtitle: const Text('2 Jam 15 Menit (Dialihkan ke membaca modul)'),
            ),
          ),
        ],
      ),
    );
  }
}
