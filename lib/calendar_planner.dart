import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

const _ink=Color(0xff18181B), _lavender=Color(0xffC4B5FD), _yellow=Color(0xffFDE68A), _mint=Color(0xffA7F3D0);

class CalendarPlanner extends StatefulWidget {
  final List<Map<String,dynamic>> tasks;
  final Future<void> Function() onSave;
  final Future<void> Function(Map<String,dynamic>) onNotify;
  const CalendarPlanner({super.key,required this.tasks,required this.onSave,required this.onNotify});
  @override State<CalendarPlanner> createState()=>_CalendarPlannerState();
}
class _CalendarPlannerState extends State<CalendarPlanner> {
  DateTime selected=DateTime.now(), visible=DateTime(DateTime.now().year,DateTime.now().month);
  bool sameDay(DateTime a,DateTime b)=>a.year==b.year&&a.month==b.month&&a.day==b.day;
  DateTime? taskDate(Map<String,dynamic> t)=>DateTime.tryParse('${t['date']??''}');
  List<Map<String,dynamic>> forDay(DateTime d)=>widget.tasks.where((t){final v=taskDate(t);return v!=null&&sameDay(v,d);}).toList()..sort((a,b)=>('${a['date']}').compareTo('${b['date']}'));
  void changeMonth(int delta){setState(() {visible=DateTime(visible.year,visible.month+delta);selected=DateTime(visible.year,visible.month,1);});}
  Future<void> editAgenda([Map<String,dynamic>? existing]) async {
    final title=TextEditingController(text: (existing == null ? '' : (existing['title'] ?? '').toString()));
    final description=TextEditingController(text: (existing == null ? '' : (existing['description'] ?? '').toString()));
    DateTime date=taskDate(existing??{})??DateTime(selected.year,selected.month,selected.day,9);
    String category=existing == null ? 'Kegiatan' : (existing['category'] ?? 'Kegiatan').toString();
    String priority=existing == null ? 'Sedang' : (existing['priority'] ?? 'Sedang').toString();
    bool done=existing != null && existing['done'] == true;
    final result=await showDialog<bool>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,update)=>AlertDialog(
      title:Text(existing==null?'Tambah agenda':'Edit agenda'),scrollable:true,
      content:SizedBox(width:410,child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        TextField(controller:title,decoration:const InputDecoration(labelText:'Nama agenda *')),
        const SizedBox(height:12),TextField(controller:description,maxLines:2,decoration:const InputDecoration(labelText:'Keterangan (opsional)')),
        const SizedBox(height:12),OutlinedButton.icon(onPressed:()async{final d=await showDatePicker(context:ctx,initialDate:date,firstDate:DateTime(2020),lastDate:DateTime(2100));if(d!=null)update(()=>date=DateTime(d.year,d.month,d.day,date.hour,date.minute));},icon:const Icon(Icons.calendar_month),label:Text(DateFormat('dd MMMM yyyy','id_ID').format(date))),
        const SizedBox(height:8),OutlinedButton.icon(onPressed:()async{final t=await showTimePicker(context:ctx,initialTime:TimeOfDay.fromDateTime(date));if(t!=null)update(()=>date=DateTime(date.year,date.month,date.day,t.hour,t.minute));},icon:const Icon(Icons.access_time),label:Text(DateFormat('HH:mm').format(date))),
        const SizedBox(height:8),DropdownButtonFormField<String>(value:category,decoration:const InputDecoration(labelText:'Kategori'),items:['Kegiatan','Tugas','Pengingat','Pribadi'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>update(()=>category=v??category)),
        const SizedBox(height:8),DropdownButtonFormField<String>(value:priority,decoration:const InputDecoration(labelText:'Prioritas'),items:['Rendah','Sedang','Tinggi'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>update(()=>priority=v??priority)),
        if(existing!=null)CheckboxListTile(contentPadding:EdgeInsets.zero,title:const Text('Agenda selesai'),value:done,onChanged:(v)=>update(()=>done=v??false)),
      ])),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Batal')),FilledButton(onPressed:(){if(title.text.trim().isEmpty){ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content:Text('Nama agenda wajib diisi')));return;}Navigator.pop(ctx,true);},child:const Text('Simpan'))],
    )));
    if(result==true){
      final item=existing??<String,dynamic>{'id':DateTime.now().microsecondsSinceEpoch.remainder(2000000000),'steps':<String>[]};
      item.addAll({'title':title.text.trim(),'description':description.text.trim(),'date':date.toIso8601String(),'category':category,'priority':priority,'done':done});
      if(existing==null)widget.tasks.add(item);
      await widget.onNotify(item);await widget.onSave();
      if(mounted)setState((){selected=DateTime(date.year,date.month,date.day);visible=DateTime(date.year,date.month);});
    }
    title.dispose();description.dispose();
  }
  Future<void> deleteAgenda(Map<String,dynamic> item) async {
    final confirm=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Hapus agenda?'),content:Text('Hapus "${item['title']}"?'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Batal')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Hapus'))]));
    if(confirm!=true)return;
    widget.tasks.remove(item);await widget.onSave();if(mounted)setState((){});
  }
  @override Widget build(BuildContext context){
    final first=DateTime(visible.year,visible.month,1),offset=first.weekday-1;
    final count=DateTime(visible.year,visible.month+1,0).day;
    final items=forDay(selected);
    return ListView(children:[
      const Text('Kalender & Agenda',style:TextStyle(fontSize:24,fontWeight:FontWeight.w900)),
      const SizedBox(height:4),const Text('Pilih tanggal untuk melihat dan mengatur kegiatan.',style:TextStyle(color:Color(0xff52525B))),const SizedBox(height:18),
      Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:Colors.white,border:Border.all(color:_ink,width:2),borderRadius:BorderRadius.circular(12),boxShadow:const [BoxShadow(color:_ink,offset:Offset(4,4))]),child:Column(children:[
        Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[IconButton(onPressed:()=>changeMonth(-1),icon:const Icon(Icons.chevron_left)),Text(DateFormat('MMMM yyyy','id_ID').format(visible),style:const TextStyle(fontSize:19,fontWeight:FontWeight.w900)),IconButton(onPressed:()=>changeMonth(1),icon:const Icon(Icons.chevron_right))]),
        const SizedBox(height:12),GridView.builder(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:7,childAspectRatio:1.15,crossAxisSpacing:4,mainAxisSpacing:4),itemCount:7+((offset+count+6)~/7)*7,itemBuilder:(ctx,i){
          if(i<7)return Center(child:Text(['Sen','Sel','Rab','Kam','Jum','Sab','Min'][i],style:const TextStyle(fontWeight:FontWeight.bold,fontSize:11)));
          final day=i-7-offset+1;if(day<1||day>count)return const SizedBox.shrink();
          final d=DateTime(visible.year,visible.month,day),active=sameDay(d,selected),has=forDay(d).isNotEmpty;
          return InkWell(onTap:()=>setState(()=>selected=d),borderRadius:BorderRadius.circular(7),child:Container(decoration:BoxDecoration(color:active?_lavender:Colors.white,border:Border.all(color:active?_ink:const Color(0xffE4E4E7),width:active?2:1),borderRadius:BorderRadius.circular(7)),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Text('$day',style:TextStyle(fontWeight:active?FontWeight.w900:FontWeight.w500)),if(has)Container(margin:const EdgeInsets.only(top:3),width:6,height:6,decoration:const BoxDecoration(color:_ink,shape:BoxShape.circle))])));
        }),
        const SizedBox(height:12),const Row(children:[Icon(Icons.circle,size:8),SizedBox(width:6),Text('Tanggal dengan agenda',style:TextStyle(fontSize:12))]),
      ])),
      const SizedBox(height:24),Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Agenda ${DateFormat('dd MMMM yyyy','id_ID').format(selected)}',style:const TextStyle(fontSize:17,fontWeight:FontWeight.w900)),Text('${items.length} agenda terjadwal',style:const TextStyle(color:Color(0xff52525B)))])),FilledButton.icon(onPressed:()=>editAgenda(),icon:const Icon(Icons.add),label:const Text('Tambah'))]),
      const SizedBox(height:12),if(items.isEmpty)Container(padding:const EdgeInsets.all(25),decoration:BoxDecoration(color:Colors.white,border:Border.all(color:_ink,width:2),borderRadius:BorderRadius.circular(10)),child:const Column(children:[Icon(Icons.event_available,size:36),SizedBox(height:8),Text('Belum ada agenda di tanggal ini')]))else ...items.asMap().entries.map((entry){final t=entry.value,d=taskDate(t)!;return Container(margin:const EdgeInsets.only(bottom:10),padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:entry.key.isEven?_yellow:_mint,border:Border.all(color:_ink,width:2),borderRadius:BorderRadius.circular(10)),child:Row(children:[Checkbox(value:t['done']==true,onChanged:(v)async{setState(()=>t['done']=v==true);await widget.onNotify(t);await widget.onSave();}),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('${t['title']}',style:TextStyle(fontWeight:FontWeight.w800,decoration:t['done']==true?TextDecoration.lineThrough:null)),Text('${DateFormat('HH:mm').format(d)}  •  ${t['category']??'Kegiatan'}',style:const TextStyle(fontSize:12)),if('${t['description']??''}'.isNotEmpty)Text('${t['description']}',style:const TextStyle(fontSize:12))])),IconButton(tooltip:'Edit',onPressed:()=>editAgenda(t),icon:const Icon(Icons.edit_outlined)),IconButton(tooltip:'Hapus',onPressed:()=>deleteAgenda(t),icon:const Icon(Icons.delete_outline))]));}),
      const SizedBox(height:30),
    ]);
  }
}
