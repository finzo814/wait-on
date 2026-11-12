import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _panel = Color(0xffFFFFFF);
const _mint = Color(0xff15803D);
const _purple = Color(0xff7C3AED);

class WaitOnExtras extends StatefulWidget {
  const WaitOnExtras({super.key,required this.tasks,required this.onQuickAdd,required this.onChanged});
  final List<Map<String,dynamic>> tasks;
  final Future<void> Function(String) onQuickAdd;
  final Future<void> Function() onChanged;
  @override State<WaitOnExtras> createState()=>_WaitOnExtrasState();
}
class _WaitOnExtrasState extends State<WaitOnExtras> {
  String energy='Sedang';
  final reflection=TextEditingController();
  List<Map<String,dynamic>> notes=[];
  @override void initState(){super.initState();_load();}
  @override void dispose(){reflection.dispose();super.dispose();}
  Future<void> _load() async {final prefs=await SharedPreferences.getInstance();if(!mounted)return;setState((){energy=prefs.getString('energy')??'Sedang';notes=(jsonDecode(prefs.getString('reflections')??'[]') as List).map((e)=>Map<String,dynamic>.from(e)).toList();});}
  Future<void> _save()async{final prefs=await SharedPreferences.getInstance();await prefs.setString('energy',energy);await prefs.setString('reflections',jsonEncode(notes));}
  Widget panel(String title,Widget body)=>Card(color:_panel,margin:const EdgeInsets.only(bottom:16),child:Padding(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontSize:17,fontWeight:FontWeight.w800)),const SizedBox(height:12),body])));
  Future<void> quickAdd() async {final c=TextEditingController();final value=await showDialog<String>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Quick Capture'),content:TextField(controller:c,autofocus:true,decoration:const InputDecoration(hintText:'Apa yang ingin dikerjakan?'),onSubmitted:(v)=>Navigator.pop(ctx,v)),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Batal')),FilledButton(onPressed:()=>Navigator.pop(ctx,c.text),child:const Text('Tambahkan'))]));c.dispose();if(value!=null&&value.trim().isNotEmpty)await widget.onQuickAdd(value.trim());}
  @override Widget build(BuildContext context){
    final now=DateTime.now();
    final open=widget.tasks.where((t)=>t['done']!=true).toList();
    int score(Map<String,dynamic> t){var n={'Tinggi':30,'Sedang':20,'Rendah':10}[t['priority']]??20;final date=DateTime.tryParse('${t['date']}');if(date!=null){final days=date.difference(now).inDays;if(days<0)n+=50;else if(days==0)n+=40;else if(days<3)n+=25;}final duration=t['estimatedMinutes'] as int? ??25;if(energy=='Rendah'&&duration<=25)n+=18;if(energy=='Tinggi'&&duration>=25)n+=12;return n;}
    open.sort((a,b)=>score(b).compareTo(score(a)));
    final completed=widget.tasks.where((t)=>t['done']==true).toList();
    final cutoff=now.subtract(const Duration(days:7));
    final recent=completed.where((t){final d=DateTime.tryParse('${t['completedAt']}');return d!=null&&d.isAfter(cutoff);}).length;
    final overdue=open.where((t){final d=DateTime.tryParse('${t['date']}');return d!=null&&d.isBefore(now);}).length;
    final totalFocus=widget.tasks.fold<int>(0,(sum,t)=>sum+(t['focusSeconds'] as int? ?? 0));
    return ListView(children:[
      const Text('Smart Planner & Insights',style:TextStyle(fontSize:24,fontWeight:FontWeight.w800)),
      const SizedBox(height:6),const Text('Bantu tentukan langkah berikutnya dan tinjau progres.',style:TextStyle(color:Color(0xff52525B))),const SizedBox(height:18),
      panel('⚡ Rekomendasi aktivitas',Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Text('Tingkat energi saat ini (berbeda dari prioritas tugas):',style:TextStyle(color:Color(0xff52525B))),const SizedBox(height:10),
        Wrap(spacing:8,children:['Rendah','Sedang','Tinggi'].map((v)=>ChoiceChip(label:Text(v),selected:energy==v,onSelected:(_){setState(()=>energy=v);_save();})).toList()),
        const SizedBox(height:10),if(open.isEmpty)const Text('Semua tugas selesai! Tambahkan aktivitas baru.'),
        ...open.take(5).map((t)=>ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.bolt,color:_mint),title:Text('${t['title']}'),subtitle:Text('Prioritas ${t['priority']??'Sedang'} • ${t['estimatedMinutes']??25} menit'),trailing:Text('${score(t)}',style:const TextStyle(color:_purple)))),
        const Text('Skor bersifat perkiraan dari tenggat, prioritas, durasi, dan energi.',style:TextStyle(fontSize:11,color:Colors.white54))
      ])),
      panel('✍️ Quick Capture',FilledButton.icon(onPressed:quickAdd,icon:const Icon(Icons.add),label:const Text('Catat aktivitas baru'))),
      panel('📊 Ringkasan 7 hari',Column(children:[
        Row(children:[Expanded(child:_stat('Selesai',recent.toString())),const SizedBox(width:8),Expanded(child:_stat('Terlambat',overdue.toString())),const SizedBox(width:8),Expanded(child:_stat('Fokus tugas','${totalFocus~/60} m'))]),
        const SizedBox(height:12),const Text('Perhitungan 7 hari untuk tugas selesai menggunakan waktu selesai yang tercatat sejak pembaruan ini.',style:TextStyle(color:Colors.white54,fontSize:11)),
      ])),
      panel('📝 Refleksi harian',Column(children:[
        TextField(controller:reflection,minLines:2,maxLines:4,maxLength:500,decoration:const InputDecoration(hintText:'Apa yang berhasil? Apa kendala hari ini?',border:OutlineInputBorder())),
        Align(alignment:Alignment.centerRight,child:FilledButton.icon(onPressed:(){final value=reflection.text.trim();if(value.isEmpty)return;setState((){notes.insert(0,{'date':now.toIso8601String(),'text':value});reflection.clear();});_save();},icon:const Icon(Icons.save_outlined),label:const Text('Simpan refleksi'))),
        ...notes.take(7).map((n)=>ListTile(contentPadding:EdgeInsets.zero,title:Text('${n['text']}'),subtitle:Text('${n['date']}'.split('T').first),trailing:IconButton(icon:const Icon(Icons.delete_outline),onPressed:(){setState(()=>notes.remove(n));_save();})))
      ])),
      const SizedBox(height:20),
    ]);
  }
  Widget _stat(String label,String value)=>Container(padding:const EdgeInsets.symmetric(vertical:16,horizontal:10),decoration:BoxDecoration(color:const Color(0xffFDE68A),borderRadius:BorderRadius.circular(14)),child:Column(children:[Text(value,style:const TextStyle(color:_mint,fontSize:21,fontWeight:FontWeight.bold)),Text(label,style:const TextStyle(fontSize:11,color:Color(0xff52525B)))]));
}
