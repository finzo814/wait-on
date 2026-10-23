import 'waiton_extras.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

const bg=Color(0xff0c1022), panel=Color(0xff191e37), accent=Color(0xffa995ff);
const mint=Color(0xff65e5ca), soft=Color(0xffaeb6d5);
final notifications=FlutterLocalNotificationsPlugin();
Future<void> initNotifications() async {
  if (kIsWeb) return;
  tzdata.initializeTimeZones();
  try { tz.setLocalLocation(tz.getLocation(await FlutterTimezone.getLocalTimezone())); } catch (_) {}
  await notifications.initialize(const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher'), iOS: DarwinInitializationSettings()));
  await notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
}
Future<void> notifyTask(Map<String,dynamic> t) async {
  if (kIsWeb) return;
  final id=t['id'] as int;
  await notifications.cancel(id);
  if(t['done']==true || t['date']==null) return;
  final d=DateTime.tryParse(t['date']);
  if(d==null || !d.isAfter(DateTime.now())) return;
  await notifications.zonedSchedule(id, 'WaitOn • Waktunya mulai!', t['title'] as String,
    tz.TZDateTime.from(d,tz.local), const NotificationDetails(android: AndroidNotificationDetails('waiton_reminders','Pengingat WaitOn',channelDescription:'Pengingat kegiatan yang dijadwalkan',importance:Importance.max,priority:Priority.high,playSound:true),iOS:DarwinNotificationDetails(presentSound:true)),
    androidScheduleMode:AndroidScheduleMode.inexactAllowWhileIdle,
    uiLocalNotificationDateInterpretation:UILocalNotificationDateInterpretation.absoluteTime);
}
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  Intl.defaultLocale = 'id_ID';
  if (!kIsWeb) {
    try {
      await initNotifications();
    } catch (error) {
      debugPrint('Inisialisasi notifikasi gagal: $error');
    }
  }
  runApp(const WaitOnApp());
}
class WaitOnApp extends StatelessWidget {const WaitOnApp({super.key}); @override Widget build(BuildContext context)=>MaterialApp(title:'WaitOn',debugShowCheckedModeBanner:false,theme:ThemeData.dark(useMaterial3:true).copyWith(scaffoldBackgroundColor:bg,colorScheme:ColorScheme.fromSeed(seedColor:accent,brightness:Brightness.dark),cardTheme:CardThemeData(color:panel,elevation:0,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(22)))),home:const Home());}
class Home extends StatefulWidget {const Home({super.key});@override State<Home> createState()=>_HomeState();}
class _HomeState extends State<Home> {
  bool showExtras=false;
  Map<String, String> _lastTaskStates={};
  int tab=0, minutes=2, remain=120, focusTotal=0; Timer? timer; bool running=false;
  List<Map<String,dynamic>> tasks=[],wishes=[];
  final pages=['Dashboard','Aktivitas','Wishlist','Kalender','Do It Now'];
  @override void initState(){super.initState();load();}
  @override void dispose(){timer?.cancel();super.dispose();}
  Future<void> load() async {
    final p=await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      tasks=(jsonDecode(p.getString('tasks')??'[]') as List).map((e)=>Map<String,dynamic>.from(e)).toList();
      wishes=(jsonDecode(p.getString('wishes')??'[]') as List).map((e)=>Map<String,dynamic>.from(e)).toList();
      focusTotal=p.getInt('focus')??0;
    });
    _lastTaskStates={for(final t in tasks) '${t['id']}':jsonEncode(t)};
    for(final t in tasks){await notifyTask(t);}
  }
  Future<void> save() async {
    final p=await SharedPreferences.getInstance();
    final events=<Map<String,dynamic>>[];
    final current=<String,String>{};
    for(final t in tasks) {
      final key='${t['id']}';
      current[key]=jsonEncode(t);
      final old=_lastTaskStates[key];
      if(old==null) {
        events.add({'action':'Aktivitas dibuat','title':t['title'],'time':DateTime.now().toIso8601String()});
      } else if(old!=current[key]) {
        final previous=Map<String,dynamic>.from(jsonDecode(old));
        final action=previous['done']!=t['done'] ? (t['done']==true?'Aktivitas diselesaikan':'Aktivitas dibuka kembali') : previous['date']!=t['date']?'Jadwal diubah / ditunda':'Aktivitas diedit';
        events.add({'action':action,'title':t['title'],'time':DateTime.now().toIso8601String()});
      }
    }
    for(final key in _lastTaskStates.keys) {
      if(!current.containsKey(key)) {
        final old=Map<String,dynamic>.from(jsonDecode(_lastTaskStates[key]!));
        events.add({'action':'Aktivitas dihapus','title':old['title'],'time':DateTime.now().toIso8601String()});
      }
    }
    _lastTaskStates=current;
    if(events.isNotEmpty) {
      final history=(jsonDecode(p.getString('waiton_timeline')??'[]') as List);
      history.addAll(events);
      if(history.length>300) history.removeRange(0,history.length-300);
      await p.setString('waiton_timeline',jsonEncode(history));
    }
    await p.setString('tasks',jsonEncode(tasks));
    await p.setString('wishes',jsonEncode(wishes));
    await p.setInt('focus',focusTotal);
    if(mounted)setState((){});
  }
  Future<void> quickCapture(String title) async {
    tasks.add({'id':DateTime.now().millisecondsSinceEpoch.remainder(2147483647), 'title':title, 'description':'', 'category':'Pribadi', 'priority':'Sedang', 'date':null, 'done':false});
    await save();
    if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Aktivitas tersimpan!')));
  }
  String dateOf(dynamic v){if(v==null)return 'Belum dijadwalkan'; final d=DateTime.tryParse(v.toString());return d==null?'Belum dijadwalkan':DateFormat('dd MMM yyyy • HH:mm','id_ID').format(d);}
  void editTask([Map<String,dynamic>? old]) async {
    final title=TextEditingController(text:old?['title']??'');final desc=TextEditingController(text:old?['description']??'');String category=old?['category']??'Pribadi',priority=old?['priority']??'Sedang';DateTime? date=DateTime.tryParse(old?['date']??'');
    await showDialog(context:context,builder:(c)=>StatefulBuilder(builder:(c,update)=>AlertDialog(title:Text(old==null?'Tambah Aktivitas':'Edit Aktivitas'),scrollable:true,content:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:title,maxLength:100,decoration:const InputDecoration(labelText:'Judul *')),TextField(controller:desc,maxLength:500,maxLines:2,decoration:const InputDecoration(labelText:'Deskripsi')),DropdownButtonFormField<String>(value:category,items:['Kuliah','Kerja','Pribadi','Lainnya'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>update(()=>category=v!)),DropdownButtonFormField<String>(value:priority,items:['Rendah','Sedang','Tinggi'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>update(()=>priority=v!)),TextButton.icon(onPressed:()async{final d=await showDatePicker(context:c,initialDate:date??DateTime.now(),firstDate:DateTime(2020),lastDate:DateTime(2100));if(d==null)return;if(!c.mounted)return;final time=await showTimePicker(context:c,initialTime:TimeOfDay.fromDateTime(date??DateTime.now()));if(time!=null)update(()=>date=DateTime(d.year,d.month,d.day,time.hour,time.minute));},icon:const Icon(Icons.event),label:Text(date==null?'Pilih tanggal & jam':dateOf(date!.toIso8601String()))),if(date!=null)TextButton(onPressed:()=>update(()=>date=null),child:const Text('Hapus jadwal'))]),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Batal')),FilledButton(onPressed:()async{if(title.text.trim().isEmpty)return;final item=<String,dynamic>{'id':old?['id']??DateTime.now().millisecondsSinceEpoch.remainder(2147483647),'title':title.text.trim(),'description':desc.text.trim(),'category':category,'priority':priority,'date':date?.toIso8601String(),'done':old?['done']??false};setState((){if(old==null){tasks.add(item);}else{tasks[tasks.indexOf(old)]=item;}});await save();await notifyTask(item);if(c.mounted)Navigator.pop(c);},child:const Text('Simpan'))])));
  }
  void editWish([Map<String,dynamic>? old]) async {final title=TextEditingController(text:old?['title']??'');final desc=TextEditingController(text:old?['description']??'');String category=old?['category']??'Pribadi';await showDialog(context:context,builder:(c)=>StatefulBuilder(builder:(c,upd)=>AlertDialog(title:Text(old==null?'Tambah Wishlist':'Edit Wishlist'),content:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:title,decoration:const InputDecoration(labelText:'Judul *')),TextField(controller:desc,decoration:const InputDecoration(labelText:'Deskripsi')),DropdownButtonFormField<String>(value:category,items:['Kuliah','Kerja','Pribadi','Lainnya'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>upd(()=>category=v!))]),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Batal')),FilledButton(onPressed:()async{if(title.text.trim().isEmpty)return;final item=<String,dynamic>{'id':old?['id']??DateTime.now().millisecondsSinceEpoch,'title':title.text.trim(),'description':desc.text.trim(),'category':category,'done':old?['done']??false};if(old==null){wishes.add(item);}else{wishes[wishes.indexOf(old)]=item;}await save();if(c.mounted)Navigator.pop(c);},child:const Text('Simpan'))])));}
  Future<void> scheduleWish(Map<String,dynamic> w) async {final d=await showDatePicker(context:context,initialDate:DateTime.now(),firstDate:DateTime.now(),lastDate:DateTime(2100));if(d==null||!mounted)return;final time=await showTimePicker(context:context,initialTime:TimeOfDay.now());if(time==null)return;final item=<String,dynamic>{'id':DateTime.now().millisecondsSinceEpoch.remainder(2147483647),'title':w['title'],'description':w['description'],'category':w['category'],'priority':'Sedang','date':DateTime(d.year,d.month,d.day,time.hour,time.minute).toIso8601String(),'done':false,'wishId':w['id']};tasks.add(item);await save();await notifyTask(item);}
  Future<void> snooze(Map<String,dynamic> t,int m)async{final current=DateTime.tryParse(t['date']??'');final base=current!=null&&current.isAfter(DateTime.now())?current:DateTime.now();t['date']=base.add(Duration(minutes:m)).toIso8601String();await save();await notifyTask(t);}
  void complete(Map<String,dynamic> t)async{t['done']=!(t['done'] as bool);if(t['done']==true&&t['wishId']!=null){for(final w in wishes){if(w['id']==t['wishId'])w['done']=true;}}await save();await notifyTask(t);}
  Widget tile(Map<String,dynamic> t){
    final isDone=t['done']==true;
    final priority=(t['priority']??'Sedang').toString();
    final pc=priority=='Tinggi'?const Color(0xffff9aaf):priority=='Rendah'?mint:const Color(0xffffd48b);
    return Container(margin:const EdgeInsets.only(bottom:12),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(22),border:Border.all(color:Colors.white.withOpacity(.055))),child:Padding(padding:const EdgeInsets.all(17),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(crossAxisAlignment:CrossAxisAlignment.start,children:[InkWell(onTap:()=>complete(t),borderRadius:BorderRadius.circular(30),child:AnimatedSwitcher(duration:const Duration(milliseconds:250),child:Icon(isDone?Icons.check_circle_rounded:Icons.radio_button_unchecked_rounded,key:ValueKey(isDone),size:29,color:isDone?mint:accent))),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('${t['title']}',style:TextStyle(fontWeight:FontWeight.w700,fontSize:16,decoration:isDone?TextDecoration.lineThrough:null)),const SizedBox(height:5),Text('${t['category']}  •  ${dateOf(t['date'])}',style:const TextStyle(color:soft,fontSize:12))])),Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:6),decoration:BoxDecoration(color:pc.withOpacity(.12),borderRadius:BorderRadius.circular(30)),child:Text(priority,style:TextStyle(color:pc,fontSize:11,fontWeight:FontWeight.w700)))]),
      if((t['description']??'').toString().isNotEmpty)Padding(padding:const EdgeInsets.only(top:12,left:41),child:Text('${t['description']}',style:const TextStyle(color:soft))),
      const SizedBox(height:7),Padding(padding:const EdgeInsets.only(left:32),child:Wrap(spacing:4,children:[TextButton.icon(onPressed:()=>editTask(t),icon:const Icon(Icons.edit_outlined,size:16),label:const Text('Edit')),if(!isDone)PopupMenuButton<int>(tooltip:'Tunda',onSelected:(m)=>snooze(t,m),itemBuilder:(_)=>[const PopupMenuItem(value:15,child:Text('15 menit')),const PopupMenuItem(value:60,child:Text('1 jam')),const PopupMenuItem(value:1440,child:Text('Besok'))],child:const Padding(padding:EdgeInsets.symmetric(horizontal:12,vertical:9),child:Text('◷ Tunda',style:TextStyle(color:accent)))),TextButton.icon(onPressed:()async{tasks.remove(t);await notifications.cancel(t['id']);await save();},icon:const Icon(Icons.delete_outline,size:16),label:const Text('Hapus'),style:TextButton.styleFrom(foregroundColor:const Color(0xffff9aaf)))]))])));
  }
  Widget dashboard(){
    final done=tasks.where((e)=>e['done']==true).length;
    final upcoming=tasks.where((e)=>e['done']!=true).toList()..sort((a,b)=>(a['date']??'9999').compareTo(b['date']??'9999'));
    final progress=tasks.isEmpty?0.0:done/tasks.length;
    return ListView(children:[
      Text(DateFormat('EEEE, dd MMMM yyyy').format(DateTime.now()),style:const TextStyle(color:soft,fontSize:13)),const SizedBox(height:7),const Text('Hari ini, waktunya berkembang ✨',style:TextStyle(fontSize:24,fontWeight:FontWeight.w800)),const SizedBox(height:20),
      Container(padding:const EdgeInsets.all(24),decoration:BoxDecoration(gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xff7058d6),Color(0xff453b9c),Color(0xff242a58)]),borderRadius:BorderRadius.circular(28)),child:Stack(children:[Positioned(right:-30,top:-25,child:Icon(Icons.auto_awesome_rounded,size:145,color:Colors.white.withOpacity(.09))),Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('✦  YOUR DAILY BOOST',style:TextStyle(color:Color(0xffddd4ff),fontWeight:FontWeight.w700,letterSpacing:1.5,fontSize:12)),const SizedBox(height:16),const Text('Pelan-pelan aja,\nyang penting mulai.',style:TextStyle(fontSize:29,fontWeight:FontWeight.w800,height:1.2)),const SizedBox(height:12),const Text('Satu langkah kecil hari ini bisa jadi pencapaian besar besok.',style:TextStyle(color:Color(0xffe2dcff),height:1.5)),const SizedBox(height:23),FilledButton.icon(style:FilledButton.styleFrom(backgroundColor:Colors.white,foregroundColor:const Color(0xff46348c),padding:const EdgeInsets.symmetric(horizontal:20,vertical:15)),onPressed:()=>editTask(),icon:const Icon(Icons.add_circle_outline),label:const Text('Tambah aktivitas',style:TextStyle(fontWeight:FontWeight.bold)))] )])),
      const SizedBox(height:16),Card(color:panel,child:ListTile(leading:const Icon(Icons.psychology_alt_outlined,color:mint),title:const Text('Ruang Aktivitas & Memory Games',style:TextStyle(fontWeight:FontWeight.bold)),subtitle:const Text('Energi, timeline, pesan masa depan, dan 4 game ingatan'),trailing:const Icon(Icons.arrow_forward_ios,size:17),onTap:()=>setState(()=>showExtras=true))),const SizedBox(height:18),LayoutBuilder(builder:(context,c){final width=c.maxWidth;final cardWidth=width>=650?(width-36)/4:(width-12)/2;return Wrap(spacing:12,runSpacing:12,children:[stat('Total aktivitas',tasks.length,Icons.layers_outlined,accent,cardWidth),stat('Belum selesai',tasks.length-done,Icons.timelapse_rounded,const Color(0xffffc783),cardWidth),stat('Selesai',done,Icons.check_circle_outline,mint,cardWidth),stat('Wishlist',wishes.where((e)=>e['done']!=true).length,Icons.favorite_border,const Color(0xffff9fca),cardWidth)]);}),
      const SizedBox(height:18),Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(24)),child:Row(children:[SizedBox(width:74,height:74,child:Stack(alignment:Alignment.center,children:[SizedBox.expand(child:CircularProgressIndicator(value:progress,strokeWidth:8,backgroundColor:Colors.white12,color:mint,strokeCap:StrokeCap.round)),Text('${(progress*100).round()}%',style:const TextStyle(fontWeight:FontWeight.w800,fontSize:17))])),const SizedBox(width:20),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Progres kamu',style:TextStyle(fontWeight:FontWeight.w800,fontSize:17)),const SizedBox(height:5),Text('$done dari ${tasks.length} aktivitas selesai',style:const TextStyle(color:soft)),const SizedBox(height:5),Text('⚡ ${focusTotal~/60} menit waktu fokus',style:const TextStyle(color:mint,fontSize:12))]))])),
      const SizedBox(height:24),Row(children:[const Expanded(child:Text('Aktivitas terdekat',style:TextStyle(fontSize:19,fontWeight:FontWeight.w800))),TextButton(onPressed:()=>setState(()=>tab=1),child:const Text('Lihat semua  →'))]),const SizedBox(height:9),...upcoming.take(5).map(tile),if(upcoming.isEmpty)Container(padding:const EdgeInsets.all(30),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(22)),child:const Column(children:[Icon(Icons.celebration_outlined,color:mint,size:36),SizedBox(height:10),Text('Belum ada aktivitas tertunda',style:TextStyle(fontWeight:FontWeight.bold)),SizedBox(height:5),Text('Yuk, tambahkan kegiatan pertamamu!',style:TextStyle(color:soft))])),const SizedBox(height:25)]);
  }
  Widget stat(String name,int count,IconData symbol,Color color,double width)=>Container(width:width,padding:const EdgeInsets.all(17),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(22),border:Border.all(color:Colors.white.withOpacity(.04))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Container(padding:const EdgeInsets.all(9),decoration:BoxDecoration(color:color.withOpacity(.13),borderRadius:BorderRadius.circular(12)),child:Icon(symbol,color:color,size:22)),const SizedBox(height:14),Text('$count',style:const TextStyle(fontSize:29,fontWeight:FontWeight.w800)),const SizedBox(height:3),Text(name,style:const TextStyle(color:soft,fontSize:12))]));
  Widget taskPage(){return ListView(children:[FilledButton.icon(onPressed:()=>editTask(),icon:const Icon(Icons.add),label:const Text('Aktivitas Baru')),const SizedBox(height:12),...tasks.map(tile),if(tasks.isEmpty)const Center(child:Text('Belum ada aktivitas'))]);}
  Widget wishPage()=>ListView(children:[FilledButton.icon(onPressed:()=>editWish(),icon:const Icon(Icons.add),label:const Text('Tambah Wishlist')),const SizedBox(height:12),...wishes.map((w)=>Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('♡ ${w['title']}',style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold)),Text('${w['category']} • ${w['description']}'),if(w['done']==true)const Text('✓ Terlaksana'),Wrap(children:[if(w['done']!=true)TextButton(onPressed:()=>scheduleWish(w),child:const Text('Jadwalkan')),TextButton(onPressed:()=>editWish(w),child:const Text('Edit')),TextButton(onPressed:(){w['done']=!(w['done'] as bool);save();},child:Text(w['done']==true?'Belum':'Terlaksana')),TextButton(onPressed:(){wishes.remove(w);save();},child:const Text('Hapus',style:TextStyle(color:Colors.redAccent)))] )])))),if(wishes.isEmpty)const Text('Belum ada wishlist')]);
  Widget calendar()=>ListView(children:[const Text('Agenda berdasarkan tanggal',style:TextStyle(fontSize:18)),const SizedBox(height:12),...((tasks.where((t)=>t['date']!=null).toList())..sort((a,b)=>(a['date'] as String).compareTo(b['date'] as String))).map(tile),if(tasks.every((t)=>t['date']==null))const Text('Belum ada kegiatan terjadwal')]);
  void startFocus(){if(running)return;setState(()=>running=true);timer=Timer.periodic(const Duration(seconds:1),(t){if(remain<=1){t.cancel();setState((){remain=0;running=false;focusTotal+=minutes*60;});save();ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Sesi fokus selesai!')));}else{setState(()=>remain--);}});}
  Widget focus()=>ListView(children:[const SizedBox(height:25),const Center(child:Icon(Icons.bolt_rounded,size:44,color:accent)),const SizedBox(height:12),const Center(child:Text('Waktunya fokus',style:TextStyle(fontSize:27,fontWeight:FontWeight.w800))),const SizedBox(height:6),const Center(child:Text('Satu hal dalam satu waktu.',style:TextStyle(color:soft))),const SizedBox(height:30),Center(child:Wrap(spacing:9,children:[2,5,15].map((n)=>ChoiceChip(label:Text('$n menit'),selected:minutes==n,onSelected:running?null:(_)=>setState((){minutes=n;remain=n*60;}))).toList())),const SizedBox(height:35),Center(child:SizedBox(width:260,height:260,child:Stack(alignment:Alignment.center,children:[SizedBox.expand(child:CircularProgressIndicator(value:1-remain/(minutes*60),strokeWidth:12,backgroundColor:panel,color:mint,strokeCap:StrokeCap.round)),Column(mainAxisAlignment:MainAxisAlignment.center,children:[const Text('FOCUS SESSION',style:TextStyle(color:soft,letterSpacing:2,fontSize:11)),const SizedBox(height:9),Text('${(remain~/60).toString().padLeft(2,'0')}:${(remain%60).toString().padLeft(2,'0')}',style:const TextStyle(fontSize:56,fontWeight:FontWeight.w800))])]))),const SizedBox(height:35),Center(child:Wrap(spacing:12,children:[FilledButton.icon(onPressed:running?null:startFocus,icon:const Icon(Icons.play_arrow_rounded),label:const Text('Mulai Fokus')),OutlinedButton.icon(onPressed:(){timer?.cancel();setState((){running=false;remain=minutes*60;});},icon:const Icon(Icons.refresh),label:const Text('Reset'))])),const SizedBox(height:24),Center(child:Text('Total fokus: ${focusTotal~/60} menit',style:const TextStyle(color:soft))),const SizedBox(height:20),const Center(child:Text('✨ Mulai dari 2 menit. Konsistensi lebih penting dari kesempurnaan.',textAlign:TextAlign.center,style:TextStyle(color:soft)))]);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: bg,
        toolbarHeight: 70,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: accent.withOpacity(.18),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(Icons.bolt_rounded, color: accent),
            ),
            const SizedBox(width: 11),
            const Text('WaitOn',
                style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: -.6)),
            const Spacer(),
            if(showExtras) IconButton(onPressed:()=>setState(()=>showExtras=false),icon:const Icon(Icons.close),tooltip:'Kembali ke dashboard'),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: panel,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Text(pages[tab],
                  style: const TextStyle(color: soft, fontSize: 12)),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 330),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(.035, .025),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: KeyedSubtree(
                  key: ValueKey(tab),
                  child: showExtras ? WaitOnExtras(tasks:tasks,onQuickAdd:quickCapture) : [dashboard(), taskPage(), wishPage(), calendar(), focus()][tab],
                ),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: showExtras ? null : FloatingActionButton.small(backgroundColor:accent,foregroundColor:bg,onPressed:()=>setState(()=>showExtras=true),tooltip:'Ruang aktivitas',child:const Icon(Icons.psychology_alt_outlined)),
      bottomNavigationBar: NavigationBar(
        height: 75,
        backgroundColor: panel,
        indicatorColor: accent.withOpacity(.24),
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() { tab = v; showExtras = false; }),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.space_dashboard_outlined),
            selectedIcon: Icon(Icons.space_dashboard_rounded),
            label: 'Home',
          ),
          NavigationDestination(icon: Icon(Icons.checklist_rounded), label: 'Aktivitas'),
          NavigationDestination(
            icon: Icon(Icons.favorite_border_rounded),
            selectedIcon: Icon(Icons.favorite_rounded),
            label: 'Wishlist',
          ),
          NavigationDestination(icon: Icon(Icons.calendar_month_outlined), label: 'Kalender'),
          NavigationDestination(
            icon: Icon(Icons.bolt_outlined),
            selectedIcon: Icon(Icons.bolt_rounded),
            label: 'Fokus',
          ),
        ],
      ),
    );
  }
}
