import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const extraBg = Color(0xff0c1022);
const extraPanel = Color(0xff191e37);
const extraPurple = Color(0xffa995ff);
const extraMint = Color(0xff65e5ca);

class WaitOnExtras extends StatefulWidget {
  const WaitOnExtras({super.key, required this.tasks, required this.onQuickAdd});
  final List<Map<String, dynamic>> tasks;
  final Future<void> Function(String) onQuickAdd;
  @override
  State<WaitOnExtras> createState() => _WaitOnExtrasState();
}

class _WaitOnExtrasState extends State<WaitOnExtras> {
  String energy = 'Sedang';
  List<Map<String, dynamic>> messages = [];
  List<Map<String, dynamic>> timeline = [];
  Map<String, int> scores = {};
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      energy = p.getString('waiton_energy') ?? 'Sedang';
      messages = (jsonDecode(p.getString('waiton_future_messages') ?? '[]') as List).map((e) => Map<String, dynamic>.from(e)).toList();
      timeline = (jsonDecode(p.getString('waiton_timeline') ?? '[]') as List).map((e) => Map<String, dynamic>.from(e)).toList();
      scores = Map<String, int>.from(jsonDecode(p.getString('waiton_game_scores') ?? '{}') as Map);
    });
  }
  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('waiton_energy', energy);
    await p.setString('waiton_future_messages', jsonEncode(messages));
    await p.setString('waiton_game_scores', jsonEncode(scores));
  }
  Widget _panel(String title, Widget child) => Card(color: extraPanel, margin: const EdgeInsets.only(bottom: 16), child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)), const SizedBox(height: 14), child])));
  Future<void> _quick() async {
    final ctrl = TextEditingController();
    final value = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(title: const Text('Quick Capture'), content: TextField(controller: ctrl, autofocus: true, maxLength: 100, decoration: const InputDecoration(hintText: 'Apa yang ingin kamu kerjakan?'), onSubmitted: (s) => Navigator.pop(ctx, s.trim())), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')), FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text.trim()), child: const Text('Simpan'))]));
    ctrl.dispose();
    if (value != null && value.isNotEmpty) await widget.onQuickAdd(value);
  }
  Future<void> _newMessage() async {
    final ctrl = TextEditingController();
    DateTime selected = DateTime.now().add(const Duration(days: 1));
    final result = await showDialog<Map<String, dynamic>>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, update) => AlertDialog(title: const Text('Pesan untuk diriku nanti'), content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: ctrl, maxLines: 3, maxLength: 300, decoration: const InputDecoration(labelText: 'Isi pesan')), const SizedBox(height: 12), OutlinedButton.icon(icon: const Icon(Icons.event), label: Text('${selected.day}/${selected.month}/${selected.year}'), onPressed: () async { final d = await showDatePicker(context: ctx, initialDate: selected, firstDate: DateTime.now(), lastDate: DateTime(2100)); if (d != null) update(() => selected = d); })]), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')), FilledButton(onPressed: () { if (ctrl.text.trim().isNotEmpty) Navigator.pop(ctx, {'id': DateTime.now().microsecondsSinceEpoch, 'text': ctrl.text.trim(), 'date': selected.toIso8601String()}); }, child: const Text('Simpan'))])));
    ctrl.dispose();
    if (result != null) { setState(() => messages.insert(0, result)); await _save(); }
  }
  void _game(String name) async {
    final result = await Navigator.push<int>(context, MaterialPageRoute(builder: (_) => MemoryGame(name: name)));
    if (result != null) { setState(() => scores[name] = max(result, scores[name] ?? 0)); await _save(); }
  }
  @override
  Widget build(BuildContext context) {
    final matches = widget.tasks.where((t) => t['done'] != true && (energy == 'Rendah' ? t['priority'] == 'Rendah' : energy == 'Tinggi' ? t['priority'] == 'Tinggi' : t['priority'] == 'Sedang')).toList();
    final today = DateTime.now();
    return ListView(children: [
      const Text('Ruang Aktivitas ✨', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
      const SizedBox(height: 6), const Text('Energi, ingatan, dan langkah kecilmu.', style: TextStyle(color: Colors.white70)), const SizedBox(height: 20),
      _panel('⚡ Energy-Based Task', Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Bagaimana energimu hari ini?'), const SizedBox(height: 12), Wrap(spacing: 8, children: ['Rendah', 'Sedang', 'Tinggi'].map((e) => ChoiceChip(label: Text(e), selected: energy == e, onSelected: (_) { setState(() => energy = e); _save(); })).toList()), const SizedBox(height: 14), Text(matches.isEmpty ? 'Belum ada tugas dengan prioritas yang cocok. Kamu bisa bermain game singkat atau menambah aktivitas.' : 'Kegiatan yang cocok:', style: const TextStyle(color: Colors.white70)), ...matches.take(4).map((t) => ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.check_circle_outline, color: extraMint), title: Text('${t['title']}'), subtitle: Text('Prioritas ${t['priority'] ?? 'Sedang'}')))])),
      _panel('✍️ Quick Capture', Align(alignment: Alignment.centerLeft, child: FilledButton.icon(onPressed: _quick, icon: const Icon(Icons.add), label: const Text('Catat aktivitas dalam sekejap')))),
      _panel('💌 Future Me Message', Column(children: [Align(alignment: Alignment.centerLeft, child: OutlinedButton.icon(onPressed: _newMessage, icon: const Icon(Icons.mail_outline), label: const Text('Tulis pesan masa depan'))), ...messages.map((m) { final date = DateTime.tryParse('${m['date']}') ?? today; final unlocked = !DateTime(date.year, date.month, date.day).isAfter(DateTime(today.year, today.month, today.day)); return ListTile(contentPadding: EdgeInsets.zero, leading: Icon(unlocked ? Icons.mark_email_read_outlined : Icons.lock_clock, color: extraPurple), title: Text(unlocked ? '${m['text']}' : 'Pesan masih terkunci'), subtitle: Text('Buka ${date.day}/${date.month}/${date.year}'), trailing: IconButton(tooltip: 'Hapus pesan', onPressed: () { setState(() => messages.remove(m)); _save(); }, icon: const Icon(Icons.delete_outline))); })])),
      _panel('🧠 Memory Games', Column(children: ['Memory Match', 'Remember the Number', 'Pattern Recall', 'Word Recall'].map((name) => ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.extension_outlined, color: extraMint), title: Text(name), subtitle: Text('Skor terbaik: ${scores[name] ?? 0}'), trailing: const Icon(Icons.chevron_right), onTap: () => _game(name))).toList())),
      _panel('🕒 Activity Timeline', Column(children: timeline.isEmpty ? [const Text('Belum ada riwayat. Buat, edit, tunda, atau selesaikan aktivitas untuk mencatat perjalananmu.')] : timeline.reversed.take(30).map((e) { final d = DateTime.tryParse('${e['time']}'); return ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.history, color: extraPurple), title: Text('${e['action']}'), subtitle: Text('${e['title']} • ${d == null ? '' : '${d.day}/${d.month} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}'}')); }).toList())),
      const SizedBox(height: 20),
    ]);
  }
}

class MemoryGame extends StatefulWidget {
  const MemoryGame({super.key, required this.name});
  final String name;
  @override State<MemoryGame> createState() => _MemoryGameState();
}
class _MemoryGameState extends State<MemoryGame> {
  final rng = Random();
  int score = 0, round = 0, index = 0;
  bool showing = false, locked = false;
  List<int> cards = [], opened = [], solved = [], sequence = [], input = [];
  List<String> words = [];
  String prompt = '';
  Timer? timer;
  static const wordBank = ['Buku','Langit','Pohon','Kopi','Sepeda','Bunga','Kucing','Bulan','Kunci','Laut','Apel','Lampu'];
  @override void initState() { super.initState(); _reset(); }
  @override void dispose() { timer?.cancel(); super.dispose(); }
  void _reset() {
    timer?.cancel();
    setState(() { round++; index = 0; showing = false; locked = false; opened = []; solved = []; input = []; sequence = [];
      if (widget.name == 'Memory Match') { cards = [...List.generate(6, (i) => i), ...List.generate(6, (i) => i)]..shuffle(rng); }
      if (widget.name == 'Remember the Number') { prompt = List.generate(min(3 + round, 8), (_) => rng.nextInt(10)).join(); showing = true; }
      if (widget.name == 'Pattern Recall') { sequence = List.generate(min(2 + round, 8), (_) => rng.nextInt(9)); showing = true; }
      if (widget.name == 'Word Recall') { words = [...wordBank]..shuffle(rng); words = words.take(min(2 + round, 6)).toList(); prompt = words.join('  •  '); showing = true; }
    });
    if (widget.name != 'Memory Match') timer = Timer(Duration(seconds: widget.name == 'Pattern Recall' ? 4 : 5), () { if (mounted) setState(() => showing = false); });
  }
  void _finish(bool correct) { if (locked) return; setState(() { locked = true; if (correct) score += 10; }); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(correct ? 'Hebat! +10 poin' : 'Belum tepat. Coba lagi!'))); Future.delayed(const Duration(milliseconds: 800), () { if (mounted) _reset(); }); }
  void _tapCard(int i) { if (locked || solved.contains(i) || opened.contains(i) || opened.length >= 2) return; setState(() => opened.add(i)); if (opened.length == 2) { final a = opened[0], b = opened[1]; if (cards[a] == cards[b]) { setState(() { solved.addAll([a,b]); opened.clear(); score += 5; }); if (solved.length == cards.length) Future.delayed(const Duration(milliseconds: 500), () { if (mounted) _reset(); }); } else { locked = true; Future.delayed(const Duration(milliseconds: 650), () { if (mounted) setState(() { opened.clear(); locked = false; }); }); } } }
  void _tapPattern(int n) { if (showing || locked) return; setState(() => input.add(n)); if (input.last != sequence[input.length - 1]) { _finish(false); } else if (input.length == sequence.length) { _finish(true); } }
  Future<void> _answerNumber() async { final c = TextEditingController(); final result = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(title: const Text('Ketik angka yang kamu ingat'), content: TextField(controller: c, keyboardType: TextInputType.number, autofocus: true), actions: [FilledButton(onPressed: () => Navigator.pop(ctx, c.text), child: const Text('Jawab'))])); c.dispose(); if (result != null) _finish(result.trim() == prompt); }
  Future<void> _answerWords() async { final c = TextEditingController(); final result = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(title: const Text('Tuliskan kata yang kamu ingat'), content: TextField(controller: c, autofocus: true, decoration: const InputDecoration(hintText: 'Pisahkan dengan koma')), actions: [FilledButton(onPressed: () => Navigator.pop(ctx, c.text), child: const Text('Jawab'))])); c.dispose(); if (result != null) { final answer = result.toLowerCase().split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toSet(); _finish(answer.length == words.length && words.every((w) => answer.contains(w.toLowerCase()))); } }
  @override Widget build(BuildContext context) {
    Widget content;
    if (widget.name == 'Memory Match') {
      content = GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: cards.length, gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.2), itemBuilder: (ctx, i) { final visible = opened.contains(i) || solved.contains(i); return InkWell(onTap: () => _tapCard(i), child: AnimatedContainer(duration: const Duration(milliseconds: 220), decoration: BoxDecoration(color: visible ? extraPurple : extraPanel, borderRadius: BorderRadius.circular(18)), child: Center(child: Text(visible ? ['★','◆','●','▲','♥','☀'][cards[i]] : '?', style: const TextStyle(fontSize: 32, color: Colors.white))))); });
    } else if (showing) {
      content = Column(children: [const Text('Ingat baik-baik!', style: TextStyle(color: extraMint)), const SizedBox(height: 24), Text(widget.name == 'Pattern Recall' ? sequence.map((n) => '${n + 1}').join(' → ') : prompt, textAlign: TextAlign.center, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)), const SizedBox(height: 20), const LinearProgressIndicator()]);
    } else if (widget.name == 'Pattern Recall') {
      content = Column(children: [const Text('Tekan kotak sesuai urutan angka yang tadi ditampilkan'), const SizedBox(height: 16), GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: 3, mainAxisSpacing: 10, crossAxisSpacing: 10, children: List.generate(9, (i) => FilledButton(onPressed: () => _tapPattern(i), style: FilledButton.styleFrom(backgroundColor: extraPanel, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))), child: Text('${i + 1}'))))]);
    } else {
      content = FilledButton.icon(onPressed: widget.name == 'Remember the Number' ? _answerNumber : _answerWords, icon: const Icon(Icons.edit), label: const Text('Masukkan jawaban'));
    }
    return Scaffold(backgroundColor: extraBg, appBar: AppBar(backgroundColor: extraBg, title: Text(widget.name), actions: [TextButton(onPressed: () => Navigator.pop(context, score), child: const Text('Selesai'))]), body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: ListView(padding: const EdgeInsets.all(22), children: [Text('Skor: $score  •  Ronde: $round', style: const TextStyle(color: extraMint, fontSize: 18)), const SizedBox(height: 26), AnimatedSwitcher(duration: const Duration(milliseconds: 250), child: KeyedSubtree(key: ValueKey('$round-$showing'), child: content)), const SizedBox(height: 24), OutlinedButton.icon(onPressed: _reset, icon: const Icon(Icons.refresh), label: const Text('Ulangi ronde'))]))));
  }
}
