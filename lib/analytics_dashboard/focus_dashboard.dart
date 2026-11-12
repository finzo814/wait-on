import 'package:flutter/material.dart';
// TODO: Tambahkan dependensi 'fl_chart: ^0.65.0' di pubspec.yaml

class FocusDashboard extends StatelessWidget {
  const FocusDashboard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dasbor Fokus & Analitik'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Visualisasi Deep Work vs Shallow Work', 
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
            ),
            const SizedBox(height: 20),
            // Placeholder untuk Grafik Pie Chart
            Container(
              height: 200,
              width: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.blueAccent.withOpacity(0.2),
                border: Border.all(color: Colors.blueAccent, width: 2),
              ),
              child: const Center(
                child: Text(
                  'Pie Chart\n\nDeep Work: 70%\nShallow Work: 30%', 
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
