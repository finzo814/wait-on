import 'package:flutter/material.dart';
import 'dart:async';

class WaitTimeTracker extends StatefulWidget {
  const WaitTimeTracker({Key? key}) : super(key: key);

  @override
  _WaitTimeTrackerState createState() => _WaitTimeTrackerState();
}

class _WaitTimeTrackerState extends State<WaitTimeTracker> {
  bool isWaiting = false;
  int waitSeconds = 0;
  Timer? _timer;

  void toggleTimer() {
    if (isWaiting) {
      _timer?.cancel();
    } else {
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() => waitSeconds++);
      });
    }
    setState(() => isWaiting = !isWaiting);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pelacak Waktu Tunggu (WaitOn)')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.hourglass_bottom, size: 64, color: Colors.orange),
            const SizedBox(height: 20),
            Text(
              isWaiting ? 'Menunggu Proses Selesai...' : 'Tidak ada antrean tunggu.', 
              style: const TextStyle(fontSize: 18)
            ),
            const SizedBox(height: 10),
            Text(
              'Durasi: ${Duration(seconds: waitSeconds).toString().split('.').first}',
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              icon: Icon(isWaiting ? Icons.stop : Icons.play_arrow),
              label: Text(isWaiting ? 'Hentikan Waktu Tunggu' : 'Mulai (Misal: Training AI/Build)'),
              style: ElevatedButton.styleFrom(
                backgroundColor: isWaiting ? Colors.redAccent : Colors.green,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)
              ),
              onPressed: toggleTimer,
            )
          ],
        ),
      ),
    );
  }
}
