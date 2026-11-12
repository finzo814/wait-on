import 'package:flutter/material.dart';

class ActivityTagging extends StatefulWidget {
  const ActivityTagging({Key? key}) : super(key: key);

  @override
  _ActivityTaggingState createState() => _ActivityTaggingState();
}

class _ActivityTaggingState extends State<ActivityTagging> {
  // Label yang sudah disesuaikan dengan rutinitas teknis/akademik
  final List<String> tags = [
    'eLMA / Penugasan LMS', 
    'GitHub / Repositori Web', 
    'Kaggle / Training Model AI', 
    'Coding Camp Preparation'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kategori Aktivitas')),
      body: ListView.builder(
        itemCount: tags.length,
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              leading: const Icon(Icons.label_important, color: Colors.teal),
              title: Text(tags[index], style: const TextStyle(fontWeight: FontWeight.w500)),
              trailing: IconButton(
                icon: const Icon(Icons.play_circle_fill, color: Colors.blue),
                onPressed: () {
                  // TODO: Mulai timer untuk kategori ini
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Mulai melacak waktu untuk: ${tags[index]}')),
                  );
                },
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(Icons.add),
        tooltip: 'Tambah Tag Baru',
      ),
    );
  }
}
