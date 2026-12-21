import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:http/http.dart' as http;

/// Endpoint server Anda (bukan API key) melalui --dart-define=WAITON_VISION_URL=...
/// POST {image_base64,ocr_text}; balas {tasks:[{title,description,date}]}
const visionUrl=String.fromEnvironment('WAITON_VISION_URL');
class CapturedTask {
  String title,description;
  DateTime? date;
  bool selected=true;
  CapturedTask(this.title,{this.description='',this.date});
  factory CapturedTask.fromJson(Map<String,dynamic> j)=>CapturedTask(
    (j['title']??'').toString(),description:(j['description']??'').toString(),
    date:DateTime.tryParse((j['date']??'').toString()));
}
class SmartCapturePage extends StatefulWidget {
  const SmartCapturePage({super.key});
  @override State<SmartCapturePage> createState()=>_SmartCapturePageState();
}
class _SmartCapturePageState extends State<SmartCapturePage> {
  final speech=stt.SpeechToText();
  final text=TextEditingController();
  final picker=ImagePicker();
  final List<CapturedTask> candidates=[];
  bool listening=false,busy=false;
  String info='Ucapkan agenda atau ambil foto. Periksa hasil sebelum disimpan.';
  @override void dispose(){speech.stop();text.dispose();super.dispose();}
  Future<void> listen()async{
    if(listening){await speech.stop();if(mounted)setState(()=>listening=false);return;}
    final available=await speech.initialize(onStatus:(v){if(v=='done'||v=='notListening'){if(mounted)setState(()=>listening=false);}},onError:(e){if(mounted)setState(()=>info='Mikrofon: ${e.errorMsg}');});
    if(!available){if(mounted)setState(()=>info='Pengenalan suara tidak tersedia. Cek izin mikrofon dan layanan speech Android.');return;}
    setState(()=>listening=true);
    await speech.listen(listenOptions: stt.SpeechListenOptions(localeId: 'id_ID'), onResult:(result){if(mounted)setState(()=>text.text=result.recognizedWords);});
  }
  void parseText(){
    final raw=text.text.trim();if(raw.isEmpty)return;
    // Pemisahan sederhana. Jadwal ambigu sengaja dibiarkan kosong untuk dipilih pengguna.
    final parts=raw.split(RegExp(r'\n+|;|\s+dan\s+(?=(?:besok|lusa|hari|jam|beli|kerjakan|pergi|rapikan|cuci))',caseSensitive:false));
    setState(() {for(final part in parts){final t=part.trim();if(t.isNotEmpty)candidates.add(CapturedTask(t,description:'Dari input suara/teks. Periksa tanggal dan waktu.'));}info='Periksa judul dan atur jadwal sebelum menyimpan.';});
  }
  Future<void> capture(ImageSource source)async{
    if(kIsWeb){setState(()=>info='OCR lokal saat ini ditujukan untuk Android/iOS.');return;}
    try{
      final image=await picker.pickImage(source:source,imageQuality:75,maxWidth:1600);
      if(image==null)return;
      setState(()=>busy=true);
      final recognizer=TextRecognizer(script:TextRecognitionScript.latin);
      String ocr='';
      try {ocr=(await recognizer.processImage(InputImage.fromFilePath(image.path))).text;}
      finally {await recognizer.close();}
      if(!mounted)return;
      if(ocr.trim().isNotEmpty){setState(()=>text.text=ocr);parseText();}
      if(visionUrl.isNotEmpty){
        try{
          final bytes=await image.readAsBytes();
          final response=await http.post(Uri.parse(visionUrl),headers:{'Content-Type':'application/json'},body:jsonEncode({'image_base64':base64Encode(bytes),'ocr_text':ocr})).timeout(const Duration(seconds:35));
          if(response.statusCode!=200)throw Exception('HTTP ${response.statusCode}');
          final data=jsonDecode(response.body) as Map<String,dynamic>;
          final tasks=(data['tasks'] as List? ??[]).whereType<Map>().map((e)=>CapturedTask.fromJson(Map<String,dynamic>.from(e))).where((t)=>t.title.trim().isNotEmpty).toList();
          if(mounted)setState((){candidates.addAll(tasks);info='Hasil AI Vision dan OCR tersedia. Tinjau sebelum menyimpan.';});
        }catch(e){if(mounted)setState(()=>info='OCR berhasil. Analisis objek gagal: $e');}
      }else if(mounted){setState(()=>info='OCR selesai. Pengenalan objek membutuhkan endpoint AI Vision di server (lihat README).');}
    }catch(e){if(mounted)setState(()=>info='Tidak dapat memproses foto: $e');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> edit(CapturedTask task)async{
    final c=TextEditingController(text:task.title);
    DateTime? selected=task.date;
    await showDialog<void>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,update)=>AlertDialog(
      title:const Text('Periksa kegiatan'),content:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:c,decoration:const InputDecoration(labelText:'Nama kegiatan')),
      TextButton.icon(onPressed:()async{final day=await showDatePicker(context:ctx,initialDate:selected??DateTime.now(),firstDate:DateTime(2020),lastDate:DateTime(2100));if(day==null||!ctx.mounted)return;final time=await showTimePicker(context:ctx,initialTime:TimeOfDay.fromDateTime(selected??DateTime.now()));if(time!=null)update(()=>selected=DateTime(day.year,day.month,day.day,time.hour,time.minute));},icon:const Icon(Icons.event),label:Text(selected==null?'Pilih jadwal':selected.toString().substring(0,16))),
      if(selected!=null)TextButton(onPressed:()=>update(()=>selected=null),child:const Text('Tanpa jadwal'))]),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Batal')),FilledButton(onPressed:(){if(c.text.trim().isEmpty)return;setState((){task.title=c.text.trim();task.date=selected;});Navigator.pop(ctx);},child:const Text('Terapkan'))])));
    c.dispose();
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Smart Capture')),
    body:SafeArea(child:ListView(padding:const EdgeInsets.all(18),children:[
      const Text('Voice to Task',style:TextStyle(fontSize:21,fontWeight:FontWeight.bold)),const SizedBox(height:10),
      TextField(controller:text,minLines:2,maxLines:5,decoration:const InputDecoration(border:OutlineInputBorder(),hintText:'Contoh: besok kerjakan laporan jam 8 pagi')),
      const SizedBox(height:10),Wrap(spacing:8,runSpacing:8,children:[FilledButton.icon(onPressed:listen,icon:Icon(listening?Icons.stop:Icons.mic),label:Text(listening?'Hentikan':'Mulai bicara')),OutlinedButton.icon(onPressed:parseText,icon:const Icon(Icons.add_task),label:const Text('Jadikan kegiatan'))]),
      const Divider(height:38),const Text('Smart Camera',style:TextStyle(fontSize:21,fontWeight:FontWeight.bold)),const SizedBox(height:8),
      Wrap(spacing:8,runSpacing:8,children:[FilledButton.icon(onPressed:busy?null:()=>capture(ImageSource.camera),icon:const Icon(Icons.camera_alt),label:const Text('Ambil foto')),OutlinedButton.icon(onPressed:busy?null:()=>capture(ImageSource.gallery),icon:const Icon(Icons.photo_library),label:const Text('Dari galeri'))]),
      if(busy)const Padding(padding:EdgeInsets.all(16),child:LinearProgressIndicator()),
      Padding(padding:const EdgeInsets.symmetric(vertical:15),child:Text(info)),
      const Text('Pratinjau kegiatan',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
      ...candidates.map((t)=>Card(child:ListTile(leading:Checkbox(value:t.selected,onChanged:(v)=>setState(()=>t.selected=v??false)),title:Text(t.title),subtitle:Text(t.date==null?'Belum dijadwalkan':t.date.toString().substring(0,16)),trailing:IconButton(onPressed:()=>edit(t),icon:const Icon(Icons.edit_outlined))))),
      const SizedBox(height:12),FilledButton.icon(onPressed:candidates.any((t)=>t.selected)?()=>Navigator.pop(context,candidates.where((t)=>t.selected).toList()):null,icon:const Icon(Icons.check),label:const Text('Simpan kegiatan terpilih')),
      const SizedBox(height:10),const Text('Hasil pengenalan AI adalah saran, bukan fakta pasti. Periksa isi dan jadwal terlebih dahulu.',textAlign:TextAlign.center)
    ])));
}
