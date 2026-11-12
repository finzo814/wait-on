import 'package:flutter/material.dart';

// Model Data untuk Kegiatan
class AgendaItem {
  final String title;
  final DateTime startDate;
  final DateTime endDate;

  AgendaItem({
    required this.title,
    required this.startDate,
    required this.endDate,
  });
}

class CalendarPage extends StatefulWidget {
  const CalendarPage({Key? key}) : super(key: key);

  @override
  _CalendarPageState createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  // Menyimpan daftar kegiatan
  final List<AgendaItem> _agendas = [];
  
  // Menyimpan status rentang tanggal untuk filter
  DateTimeRange? _filterRange;

  // Fungsi utilitas untuk memformat tanggal (DD/MM/YYYY)
  String formatDate(DateTime date) {
    return "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
  }

  // Fungsi untuk mendapatkan daftar yang sudah difilter
  List<AgendaItem> get filteredAgendas {
    if (_filterRange == null) return _agendas;
    
    return _agendas.where((agenda) {
      // Logika: Tampilkan jika rentang waktu kegiatan beririsan dengan filter
      bool isBeforeFilter = agenda.endDate.isBefore(_filterRange!.start);
      bool isAfterFilter = agenda.startDate.isAfter(_filterRange!.end);
      return !(isBeforeFilter || isAfterFilter);
    }).toList();
  }

  // Menampilkan Dialog untuk menambah kegiatan baru
  void _showAddAgendaDialog() {
    final TextEditingController titleController = TextEditingController();
    DateTimeRange? selectedDateRange;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              backgroundColor: const Color(0xFFFFFFFF), // Warna gelap menyesuaikan tema
              title: const Text('Tambah Kegiatan', style: TextStyle(color: Colors.white)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'Nama Kegiatan',
                      labelStyle: TextStyle(color: Colors.white70),
                      hintText: 'Misal: Coding Camp DBS / Laporan eLMA',
                      hintStyle: TextStyle(color: Colors.white38),
                      enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white38)),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.date_range),
                    label: Text(selectedDateRange == null 
                        ? 'Atur Tanggal Mulai & Selesai' 
                        : '${formatDate(selectedDateRange!.start)}  s/d  ${formatDate(selectedDateRange!.end)}'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigoAccent,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () async {
                      final picked = await showDateRangePicker(
                        context: context,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                        helpText: 'Pilih Rentang Waktu Kegiatan',
                      );
                      if (picked != null) {
                        setStateDialog(() => selectedDateRange = picked);
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal', style: TextStyle(color: Colors.redAccent)),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (titleController.text.isNotEmpty && selectedDateRange != null) {
                      setState(() {
                        _agendas.add(AgendaItem(
                          title: titleController.text,
                          startDate: selectedDateRange!.start,
                          endDate: selectedDateRange!.end,
                        ));
                      });
                      Navigator.pop(context);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Judul dan rentang tanggal wajib diisi!')),
                      );
                    }
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          }
        );
      }
    );
  }

  // Menampilkan fitur filter rentang waktu
  void _selectFilterRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      helpText: 'Tampilkan kegiatan dari tanggal...',
    );
    if (picked != null) {
      setState(() {
        _filterRange = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent, // Mengikuti warna dasar app (0xFF0F172A)
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Agenda Berdasarkan Tanggal', style: TextStyle(color: Colors.white, fontSize: 18)),
        actions: [
          if (_filterRange != null)
            IconButton(
              icon: const Icon(Icons.clear, color: Colors.redAccent),
              onPressed: () => setState(() => _filterRange = null),
              tooltip: 'Hapus Filter',
            ),
          IconButton(
            icon: const Icon(Icons.filter_alt, color: Colors.blueAccent),
            onPressed: _selectFilterRange,
            tooltip: 'Filter Berdasarkan Tanggal',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Indikator jika filter sedang aktif
            if (_filterRange != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.blueAccent.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blueAccent.withOpacity(0.5)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: Colors.blueAccent, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Memfilter kegiatan: ${formatDate(_filterRange!.start)} - ${formatDate(_filterRange!.end)}',
                        style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),

            // Menampilkan list atau teks kosong
            Expanded(
              child: filteredAgendas.isEmpty
                  ? Center(
                      child: Text(
                        _filterRange == null 
                          ? 'Belum ada kegiatan terjadwal' 
                          : 'Tidak ada kegiatan pada rentang tanggal ini',
                        style: const TextStyle(color: Colors.white54, fontSize: 15),
                      ),
                    )
                  : ListView.builder(
                      itemCount: filteredAgendas.length,
                      itemBuilder: (context, index) {
                        final agenda = filteredAgendas[index];
                        return Card(
                          color: const Color(0xFFFFFFFF), // Warna gelap untuk card
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 2,
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            leading: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.indigoAccent.withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.event_note, color: Colors.indigoAccent),
                            ),
                            title: Text(
                              agenda.title, 
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4.0),
                              child: Text(
                                '${formatDate(agenda.startDate)}  s/d  ${formatDate(agenda.endDate)}',
                                style: const TextStyle(color: Colors.white60, fontSize: 13),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddAgendaDialog,
        backgroundColor: const Color(0xFFA78BFA), // Indigo khas WaitOn
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Tambah Kegiatan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
