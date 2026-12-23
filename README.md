WaitOn — All-in-One Life Management
Dokumentasi UAS Pemrograman Bergerak

WaitOn adalah aplikasi produktivitas berbasis Flutter yang membantu pengguna mengelola aktivitas harian, kebiasaan, pengingat, agenda, dan target pribadi dalam satu aplikasi.
Informasi	Keterangan
Versi	2.0.2 (build 6)
Bahasa	Dart
Framework	Flutter
Platform utama	Android
Penyimpanan	SharedPreferences (lokal)
Repository	WaitOn
1. Pengembangan Aplikasi
Tujuan dan fitur utama
WaitOn dirancang untuk memudahkan pengelolaan waktu dan meningkatkan produktivitas pengguna.
Fitur	Keterangan
Daily Planner & Task Management	Mengelola aktivitas, jadwal, prioritas, kategori, pencarian, filter dan subtask.
Recurring Activities	Mengatur pengulangan aktivitas harian, mingguan atau bulanan.
Habit Tracker	Mencatat rutinitas, riwayat dan streak kebiasaan.
Goals & Targets	Menetapkan target dan memantau progres.
Smart Reminder	Notifikasi dan alarm Android dengan opsi Matikan dan Tunda 5 menit.
Calendar Planner	Menampilkan agenda berdasarkan tanggal.
Focus Dashboard & Weekly Report	Menampilkan statistik dan ringkasan aktivitas mingguan.
Smart Capture	Memasukkan aktivitas melalui teks, suara bahasa Indonesia dan OCR foto.
Tampilan aplikasi
Berikut 12 screenshot dokumentasi tampilan WaitOn versi 2.0.2 dengan data contoh.
Home	Aktivitas
"<img src=""docs/screenshots/01-home.png"" width=""240"" alt=""Home WaitOn"">"	"<img src=""docs/screenshots/02-aktivitas.png"" width=""240"" alt=""Aktivitas"">"
Kebiasaan	Goals & Targets
"<img src=""docs/screenshots/03-kebiasaan.png"" width=""240"" alt=""Kebiasaan"">"	"<img src=""docs/screenshots/04-goals-target.png"" width=""240"" alt=""Goals dan Targets"">"
Kalender	Focus Dashboard
"<img src=""docs/screenshots/05-kalender.png"" width=""240"" alt=""Kalender"">"	"<img src=""docs/screenshots/06-focus-dashboard.png"" width=""240"" alt=""Focus Dashboard"">"
Weekly Report	Pengaturan
"<img src=""docs/screenshots/07-weekly-report.png"" width=""240"" alt=""Weekly Report"">"	"<img src=""docs/screenshots/08-pengaturan.png"" width=""240"" alt=""Pengaturan"">"
Kategori	Smart Capture
"<img src=""docs/screenshots/09-kategori-aktivitas.png"" width=""240"" alt=""Kategori"">"	"<img src=""docs/screenshots/10-smart-capture.png"" width=""240"" alt=""Smart Capture"">"
Tambah Aktivitas	Detail Aktivitas
"<img src=""docs/screenshots/11-tambah-aktivitas.png"" width=""240"" alt=""Tambah Aktivitas"">"	"<img src=""docs/screenshots/12-detail-aktivitas.png"" width=""240"" alt=""Detail Aktivitas"">"
Teknologi dan arsitektur
- Flutter & Dart: antarmuka dan logika aplikasi.
- ChangeNotifier & SharedPreferences: pengelolaan state serta penyimpanan data lokal.
- flutter_local_notifications & alarm: pengingat dan alarm.
- speech_to_text, image_picker & Google ML Kit: input suara, foto dan OCR.
Aplikasi memisahkan antarmuka, model data, pengelolaan state, penyimpanan lokal dan layanan pengingat.
Instalasi
Pastikan Flutter SDK, Android SDK dan perangkat Android atau emulator sudah tersedia.
git clone https://github.com/finzo814/wait-on.git
cd wait-on
flutter pub get
flutter run
Jika sudah memiliki project, jalankan perintah Flutter dari folder yang berisi pubspec.yaml.
Pengujian
flutter analyze
flutter test
Source menyediakan unit test migrasi/serialisasi data dan widget test navigasi. Hasil pengujian terbaru belum dikonfirmasi. Pengujian fungsional di perangkat Android diperlukan untuk aktivitas, penyimpanan, alarm, notifikasi, suara, kamera dan OCR.

Data belum tersinkronisasi antarperangkat. Alarm mengikuti izin dan kondisi perangkat Android; fitur analisis gambar AI memerlukan endpoint opsional yang belum disertakan.
2. Persiapan Publikasi Aplikasi
Informasi publikasi (draf)
Informasi	Keterangan
Nama aplikasi	WaitOn
Kategori	Produktivitas
Versi	2.0.2
Platform distribusi	Google Play (rencana)
Deskripsi singkat	Atur tugas, kebiasaan, agenda, dan target dalam satu aplikasi.
Package ID	com.example.waiton_flutter (perlu ID unik sebelum rilis)
Kontak dukungan	Perlu diisi oleh pengembang
Status	Persiapan publikasi; belum terverifikasi terbit
Deskripsi aplikasi: WaitOn membantu pengguna menyusun agenda, mencatat rutinitas, mengatur pengingat, menentukan target, dan memantau perkembangan aktivitas secara praktis.
Privasi dan izin (draf)
Data aktivitas, kebiasaan dan target disimpan secara lokal tanpa akun atau sinkronisasi cloud.
- Notifikasi dan akses alarm: untuk pengingat aktivitas pilihan pengguna.
- Mikrofon: untuk input suara.
- Kamera dan galeri: untuk mengambil foto dan membaca teks melalui OCR.
- Akses jaringan: untuk layanan terkait, termasuk endpoint analisis gambar jika dikonfigurasi. Foto dan teks OCR dapat dikirim ke endpoint tersebut apabila fitur diaktifkan.
Pengguna dapat menghapus catatan dan mengatur izin perangkat. Sebelum publikasi, lengkapi kontak pengembang, deklarasi Data Safety, dan kebijakan privasi yang sesuai dengan pemrosesan data pada build final.
Persiapan paket rilis
Setelah application ID unik, konfigurasi signing release dan persyaratan SDK ditetapkan:
flutter build apk --release
flutter build appbundle --release
Paket	Lokasi output
APK	build/app/outputs/flutter-apk/app-release.apk
AAB	build/app/outputs/bundle/release/app-release.aab
Checklist publikasi Google Play
- [x] Identitas aplikasi, deskripsi dan dokumentasi screenshot disiapkan.
- [x] Draf privasi, izin dan langkah build didokumentasikan.
- [ ] Finalisasi application ID, ikon, identitas pengembang, signing dan lisensi aset/source.
- [ ] Uji build final pada Android, termasuk alarm dan izin sensitif.
- [ ] Siapkan AAB bertanda tangan, screenshot aktual dan materi promosi.
- [ ] Lengkapi kebijakan privasi publik, Data Safety, rating konten, audiens dan deklarasi iklan.
- [ ] Unggah ke Play Console, penuhi ketentuan pengujian dan ajukan review.
Publikasi harus mengikuti aturan komunitas dan kebijakan Google Play yang berlaku, termasuk perlindungan data, penggunaan izin yang wajar, hak cipta dan informasi promosi yang sesuai dengan fungsi aplikasi.