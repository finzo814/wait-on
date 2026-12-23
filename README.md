⏳ WaitOn — All-in-One Life Management





Atur aktivitas, bangun kebiasaan, dan capai tujuan dalam satu aplikasi.

WaitOn merupakan aplikasi bergerak berbasis Flutter untuk membantu pengguna mengatur agenda, tugas, rutinitas, pengingat, dan target pribadi. Pengguna dapat memantau perkembangan melalui statistik yang dihitung dari data aktivitas dan kebiasaan yang tersimpan di perangkat.

Dokumentasi Ujian Akhir Semester — Pemrograman Bergerak
Informasi	Keterangan
Nama aplikasi	WaitOn — All-in-One Life Management
Versi aplikasi	2.0.2 (build 6)
Bahasa pemrograman	Dart
Framework	Flutter
Platform utama	Android, dengan dukungan antarmuka web terbatas
Kategori	Produktivitas
Repository	github.com/finzo814/wait-on
Status publikasi	Persiapan rilis; belum terverifikasi terbit di Google Play
Daftar Isi
- 1. Pengembangan aplikasi (80%)
  - Latar belakang dan tujuan
  - Fitur utama
  - Tampilan aplikasi
  - Teknologi dan arsitektur
  - Instalasi dan penggunaan
  - Pengujian dan keterbatasan
- 2. Dokumen persiapan publikasi (20%)
  - Informasi store listing
  - Privasi dan izin
  - Pembuatan paket rilis
  - Checklist publikasi
- Pemetaan kriteria UAS
- Referensi
1. Pengembangan aplikasi (80%)
Latar belakang dan tujuan
Pengguna sering harus memakai beberapa aplikasi terpisah untuk mencatat tugas, mengatur agenda, mengingat jadwal, dan memantau target. WaitOn menggabungkan kebutuhan tersebut agar pengelolaan kegiatan sehari-hari lebih terstruktur.

Tujuan pengembangan:
- Mempermudah pengelolaan kegiatan berdasarkan jadwal, kategori, dan prioritas.
- Membantu pengguna membangun kebiasaan dengan pencatatan rutinitas.
- Memudahkan pemantauan target terukur dan progres pencapaiannya.
- Memberikan pengingat melalui notifikasi atau alarm yang dipilih pengguna.
- Menampilkan statistik aktivitas dan laporan mingguan berdasarkan data penggunaan.
Sasaran pengguna mencakup mahasiswa, pekerja, dan masyarakat umum yang ingin mengelola waktu serta kegiatan pribadi.
Fitur utama
Fitur	Implementasi
Daily Planner	Ringkasan agenda hari ini, aktivitas tertunda, kebiasaan dan tujuan aktif.
Task Management	Tambah, ubah, hapus, selesaikan aktivitas; atur jadwal, prioritas dan kategori.
Search & Filter	Pencarian kegiatan dan filter berdasarkan status atau kategori.
Subtask Management	Pecah tugas menjadi langkah-langkah yang dapat dicentang.
Recurring Activities	Pengulangan harian, mingguan, atau bulanan; kegiatan berikutnya dibuat setelah kegiatan sekarang diselesaikan.
Habit Tracker	Tentukan hari rutinitas, catat check-in, lihat riwayat dan streak.
Goals & Targets	Tetapkan target, satuan, tenggat opsional dan pembaruan progres.
Smart Reminder	Notifikasi lokal atau alarm berulang dengan getaran, tombol Matikan dan Tunda 5 menit pada Android; bergantung pada izin dan sistem perangkat.
Calendar Planner	Kalender bulanan dan daftar aktivitas sesuai tanggal.
Activity Tagging	Kelola kategori kegiatan, kebiasaan, serta tujuan.
Focus Dashboard	Statistik aktivitas dan kebiasaan berdasarkan data tersimpan, bukan durasi focus timer.
Weekly Report	Ringkasan penyelesaian aktivitas per minggu berdasarkan tanggal aktual.
Smart Capture	Input teks, pengenalan suara bahasa Indonesia dan OCR foto; tinjau hasil sebelum menyimpannya. Analisis gambar AI memerlukan endpoint opsional yang tidak disertakan.
Tampilan aplikasi
Navigasi utama WaitOn terdiri dari Home, Aktivitas, Kalender, Insight, dan Pengaturan.
Gambar berikut merupakan dokumentasi tampilan Flutter yang telah disiapkan sebelumnya untuk versi 2.0.2 dengan data contoh fiktif. Source Dart dan konfigurasi yang dibandingkan sama dengan arsip tugas ini. Gambar bukan bukti pengujian alarm, mikrofon, kamera, atau publikasi di perangkat Android fisik.

Home dan Aktivitas
Home — ringkasan agenda	Aktivitas — pengelolaan tugas
"<img src=""docs/screenshots/01-home.png"" width=""280"" alt=""Home WaitOn"">"	"<img src=""docs/screenshots/02-aktivitas.png"" width=""280"" alt=""Daftar aktivitas WaitOn"">"
Kebiasaan dan Tujuan
Kebiasaan	Goals & Targets
"<img src=""docs/screenshots/03-kebiasaan.png"" width=""280"" alt=""Habit Tracker"">"	"<img src=""docs/screenshots/04-goals-target.png"" width=""280"" alt=""Goals dan Targets"">"
Kalender dan Insight
Calendar Planner	Focus Dashboard
"<img src=""docs/screenshots/05-kalender.png"" width=""280"" alt=""Kalender bulanan"">"	"<img src=""docs/screenshots/06-focus-dashboard.png"" width=""280"" alt=""Focus Dashboard"">"
Weekly Report	Pengaturan
"<img src=""docs/screenshots/07-weekly-report.png"" width=""280"" alt=""Weekly Report"">"	"<img src=""docs/screenshots/08-pengaturan.png"" width=""280"" alt=""Pengaturan WaitOn"">"
Kategori dan Smart Capture
Kategori aktivitas	Smart Capture
"<img src=""docs/screenshots/09-kategori-aktivitas.png"" width=""280"" alt=""Pengelolaan kategori"">"	"<img src=""docs/screenshots/10-smart-capture.png"" width=""280"" alt=""Input suara dan kamera"">"
Form dan Detail Aktivitas
Tambah aktivitas	Detail aktivitas
"<img src=""docs/screenshots/11-tambah-aktivitas.png"" width=""280"" alt=""Form tambah aktivitas"">"	"<img src=""docs/screenshots/12-detail-aktivitas.png"" width=""280"" alt=""Detail dan checklist aktivitas"">"
Teknologi dan arsitektur
Teknologi/dependensi	Fungsi
Dart & Flutter	Logika aplikasi dan antarmuka Material.
ChangeNotifier	Mengelola perubahan state dan memperbarui tampilan.
shared_preferences	Menyimpan data kegiatan, kategori, kebiasaan dan tujuan secara lokal.
flutter_local_notifications	Menampilkan pengingat lokal.
alarm & permission_handler	Menjalankan alarm penuh dan meminta akses alarm tepat waktu.
timezone & flutter_timezone	Menentukan zona waktu penjadwalan.
intl & flutter_localizations	Lokal bahasa Indonesia serta format tanggal.
speech_to_text	Mengubah masukan suara menjadi teks.
image_picker & google_mlkit_text_recognition	Memilih gambar/foto dan membaca teks di gambar.
http	Mengakses endpoint analisis gambar opsional.
flutter_test	Menyediakan pengujian unit dan widget.
Arsitektur aplikasi memisahkan tampilan, pengelolaan state, model data, penyimpanan, dan layanan pengingat.
```mermaid
flowchart TD
    U[Pengguna] --> UI[Antarmuka Flutter]
    UI --> S[WaitOnStore / ChangeNotifier]
    S --> M[Model aktivitas, kebiasaan, tujuan]
    S --> DB[(SharedPreferences lokal)]
    S --> N[NotificationService]
    N --> OS[Notifikasi dan alarm Android]
    UI --> C[Smart Capture]
    C --> R[Speech / OCR]
    C -. jika endpoint dikonfigurasi .-> V[Server analisis gambar]
    C -->|hasil ditinjau pengguna| UI
    S --> I[Dashboard dan laporan mingguan]
```
Struktur project:
WaitOn_Flutter/
├── android/                         # Konfigurasi Android
├── web/                             # Konfigurasi antarmuka web
├── lib/
│   ├── main.dart                    # Inisialisasi, tema, navigasi
│   ├── calendar_planner.dart        # Kalender kegiatan
│   ├── smart_capture.dart           # Input teks, suara, OCR
│   ├── screens/                     # Home, aktivitas, insight, pengaturan
│   ├── widgets/                     # Komponen aktivitas
│   ├── data/
│   │   ├── waiton_models.dart        # Model dan migrasi data
│   │   ├── waiton_store.dart         # State dan penyimpanan
│   │   └── notification_service.dart # Pengingat
│   └── analytics_dashboard/         # Statistik, laporan, kategori
├── test/                            # Unit test dan widget test
├── docs/screenshots/                # Dokumentasi tampilan
├── pubspec.yaml                     # Versi dan dependensi
└── README.md
Data utama terdiri dari ActivityItem, SubtaskItem, HabitItem, dan GoalItem. Model lama tasks dan wishes dimigrasikan ke model terbaru; checklist lama juga dipetakan menjadi subtask. Tidak terdapat sistem akun, database cloud, ataupun sinkronisasi antarperangkat dalam versi ini.
Instalasi dan penggunaan
Prasyarat: Flutter SDK 3.44 atau yang kompatibel dengan lockfile (Dart minimal 3.12), Android SDK, JDK 17, serta perangkat Android/emulator. Minimum Android pada Gradle adalah API 23 (Android 6.0); kompatibilitas plugin perlu diuji di perangkat sasaran.

Untuk mengunduh source ke folder baru:
git clone https://github.com/finzo814/wait-on.git
cd wait-on
flutter doctor
flutter pub get
flutter devices
flutter run
Jika sudah memiliki project, buka folder yang berisi pubspec.yaml dan mulai dari flutter doctor. Jangan melakukan clone atau inisialisasi Git ulang pada repository yang sudah ada.

Cara menggunakan aplikasi:
1. Buka Home untuk melihat ringkasan kegiatan.
2. Masuk menu Aktivitas dan tambahkan tugas beserta jadwal atau prioritasnya.
3. Jika diperlukan, aktifkan pengingat dan pilih Notifikasi atau Alarm. Izinkan akses perangkat yang diperlukan.
4. Tambahkan kebiasaan dan target pada submenu yang sesuai.
5. Lakukan check-in kebiasaan atau perbarui progres tujuan secara berkala.
6. Buka Kalender untuk melihat agenda dan Insight untuk melihat statistik.
7. Gunakan Smart Capture untuk memasukkan teks, suara, atau foto; periksa hasil dan tanggal sebelum menyimpan aktivitas.
Konfigurasi opsional Smart Capture: OCR lokal tidak membutuhkan endpoint AI Vision. Jika pengembang menyediakan layanan analisis gambar yang sesuai, aplikasinya dapat dijalankan dengan flutter run --dart-define=WAITON_VISION_URL=https://nama-server-anda/vision (ganti URL contoh dengan endpoint milik pengembang). Endpoint menerima JSON berisi image_base64 dan ocr_text, lalu mengembalikan daftar tasks dengan judul, deskripsi, serta tanggal opsional. Jangan menyimpan API key di source atau memasukkannya sebagai build flag. Tanpa server, gunakan OCR dan input teks/suara.
Pengujian dan keterbatasan
Perintah pemeriksaan:
flutter analyze
flutter test
Source menyediakan tiga unit test migrasi/serialisasi dan satu widget test navigasi.
Pengujian otomatis di source	Hasil yang diharapkan	Status
Migrasi aktivitas lama	Data dan checklist dipetakan ke subtask dengan status benar.	Test tersedia; belum dijalankan pada pemeriksaan ini
Migrasi tujuan lama	Target lama yang selesai tetap dianggap selesai.	Test tersedia; belum dijalankan
Serialisasi mode pengingat	Default Notifikasi untuk format lama, Alarm dan waktu pengingat tersimpan.	Test tersedia; belum dijalankan
Widget navigasi	Lima menu utama tampil saat aplikasi dibuka.	Test tersedia; belum dijalankan
Rencana pengujian fungsional pada Android:
Skenario	Hasil yang diharapkan	Status
Tambah, edit, cari dan hapus tugas	Daftar kegiatan sesuai perubahan dan filter.	Perlu uji
Checklist & aktivitas berulang	Subtask dapat dicentang; pengulangan selanjutnya dibuat setelah selesai.	Perlu uji
Habit Tracker dan target	Check-in dan progres tersimpan.	Perlu uji
Kalender dan Insight	Data tampil sesuai jadwal dan riwayat.	Perlu uji
Tutup dan buka ulang aplikasi	Kegiatan yang tersimpan tetap tampil.	Perlu uji
Notifikasi lokal	Pengingat muncul sesuai kondisi izin dan sistem.	Perlu uji
Alarm, Matikan, Tunda	Alarm berbunyi dengan getaran, berhenti atau dijadwalkan ulang sesuai pilihan.	Perlu uji
Izin ditolak atau perangkat terkunci	Aplikasi tetap dapat digunakan; pengingat mengikuti batasan OS.	Perlu uji
Input suara, foto, dan OCR	Hasil dapat ditinjau dan disimpan menjadi tugas.	Perlu uji
Flutter SDK tidak tersedia saat penyusunan dokumen ini sehingga hasil build, analisis dan pengujian runtime belum dapat dikonfirmasi. Status di atas tidak menyatakan bahwa pengujian telah lulus.

Keterbatasan versi ini:
- Data lokal tidak otomatis dicadangkan atau disinkronkan; menghapus data aplikasi dapat menghilangkan catatan pengguna.
- Pengingat dipengaruhi izin, mode hemat baterai dan pengaturan Android. Jika penjadwalan alarm penuh gagal, kode mencoba menggunakan notifikasi biasa. Web tidak menjalankan alarm native dan OCR lokal tersebut.
- Aktivitas berulang berikutnya baru dibuat saat tugas saat ini diselesaikan.
- Interpretasi AI Vision belum memiliki server bawaan; hasil pengenalan harus dicek pengguna.
- Bukti perancangan tugas/UTS sebelumnya tidak termasuk arsip yang diperiksa. Kesesuaian final dengan dokumen UTS perlu dikonfirmasi terhadap rancangan asli.
2. Dokumen persiapan publikasi (20%)
Informasi store listing
Rancangan materi publikasi berikut disiapkan untuk kanal distribusi Android, khususnya Google Play.
Atribut	Isi yang diusulkan
Nama	WaitOn
Kategori	Productivity / Produktivitas
Versi	2.0.2
Version code	6
Package saat ini	com.example.waiton_flutter (perlu ditetapkan ID unik sebelum rilis)
Bahasa utama	Indonesia
Sasaran	Pengguna umum
Model distribusi	Belum ditetapkan; versi tugas tidak memuat alur pembelian atau iklan yang terlihat
Deskripsi singkat	Atur tugas, kebiasaan, agenda, dan target dalam satu aplikasi.
Kontak dukungan	Perlu diisi menggunakan alamat email pengembang yang aktif
Deskripsi lengkap yang diusulkan:

WaitOn membantu pengguna mengatur kegiatan harian secara praktis. Buat tugas dan subtask, tentukan jadwal serta prioritas, pantau kebiasaan, susun target pribadi, dan lihat perkembangan melalui dashboard serta laporan mingguan.

Aktifkan notifikasi atau alarm untuk mengingat kegiatan pilihan. Gunakan kalender untuk melihat agenda, dan Smart Capture untuk membantu memasukkan kegiatan dari teks, suara, atau foto. Periksa hasil pengenalan sebelum menyimpan. Data kegiatan disimpan secara lokal pada perangkat; fitur cloud belum tersedia.

Materi visual: 12 screenshot pada bagian Tampilan Aplikasi dapat menjadi referensi dokumentasi. Sebelum publikasi, siapkan tangkapan layar Android aktual, ikon aplikasi final, feature graphic dan materi lain dengan spesifikasi Play Console yang berlaku. Jangan memasukkan data pribadi pada gambar promosi.
Privasi dan izin
Draf kebijakan privasi WaitOn — untuk ditinjau sebelum dipublikasikan

WaitOn menyimpan catatan kegiatan, kategori, jadwal, kebiasaan, dan target pada penyimpanan lokal perangkat. Versi ini tidak menyediakan akun pengguna atau sinkronisasi cloud. Pengguna dapat mengubah atau menghapus catatan melalui fitur aplikasi. Penghapusan data aplikasi atau uninstall dapat menghilangkan data lokal; perilaku cadangan sistem operasi perlu dipertimbangkan.

Mikrofon digunakan ketika pengguna memilih input suara; pemrosesan bergantung pada layanan pengenalan suara perangkat dan dapat menggunakan jaringan sesuai layanan tersebut. Kamera atau galeri digunakan ketika pengguna memilih Smart Capture. OCR memproses teks melalui ML Kit. Jika pengembang mengaktifkan endpoint AI Vision, foto dalam format base64 dan teks OCR dikirim ke endpoint tersebut ketika fitur foto digunakan. Versi standar tidak menyertakan endpoint. Sebelum mengaktifkannya untuk publik, pengembang perlu menetapkan tujuan pemrosesan, pihak penerima, retensi/penghapusan, keamanan, dan memberikan pemberitahuan serta persetujuan yang sesuai sebelum data dikirim.

Data jadwal digunakan untuk mengatur pengingat lokal. Pengguna dapat menolak atau mencabut izin melalui pengaturan Android, dengan konsekuensi bahwa fitur terkait mungkin tidak tersedia. Kontak dan tanggal berlaku kebijakan harus diisi oleh pengembang sebelum kebijakan ini diterbitkan.
Izin pada manifest	Alasan penggunaan
POST_NOTIFICATIONS	Menampilkan pengingat yang dipilih pengguna.
SCHEDULE_EXACT_ALARM	Memungkinkan penjadwalan alarm tepat waktu melalui akses khusus Android.
USE_FULL_SCREEN_INTENT	Menampilkan alarm penuh jika izin dan aturan platform mengizinkan; bukan untuk iklan atau notifikasi biasa.
FOREGROUND_SERVICE, FOREGROUND_SERVICE_MEDIA_PLAYBACK	Mendukung layanan pemutaran alarm.
VIBRATE, WAKE_LOCK	Mendukung getaran dan alarm pada kondisi perangkat tertentu.
RECEIVE_BOOT_COMPLETED	Mendukung penanganan jadwal notifikasi setelah perangkat dinyalakan ulang.
RECORD_AUDIO	Menerima input suara saat pengguna mengaktifkannya.
CAMERA	Mengambil foto untuk Smart Capture.
INTERNET	Mendukung layanan jaringan seperti endpoint analisis gambar opsional.
Sebelum rilis, tinjau manifest gabungan dari seluruh plugin, verifikasi aliran data sebenarnya, isi Data Safety berdasarkan build final, dan publikasikan kebijakan privasi pada URL yang dapat diakses publik serta tautkan dari aplikasi. Evaluasi kelayakan izin alarm layar penuh secara khusus: aplikasi produktivitas tidak otomatis memenuhi syarat akses penuh. Batasi penggunaannya untuk alarm yang benar-benar dipilih pengguna dan minta izin yang berlaku; sediakan alternatif notifikasi biasa. Draf ini bukan pengganti audit kepatuhan atau persetujuan Google Play.
Pembuatan paket rilis
Prasyarat: source telah diuji, identitas aplikasi final telah ditetapkan, target SDK memenuhi persyaratan saat pengajuan dan konfigurasi signing release telah disiapkan.

Konfigurasi Gradle yang ada masih memakai ID com.example.waiton_flutter dan debug signing pada build release. Sebelum distribusi resmi, tetapkan application ID unik, buat upload key sesuai petunjuk Flutter, dan konfigurasi signing release. Simpan keystore, kredensial dan berkas konfigurasi rahasia secara aman di luar repository.
flutter clean
flutter pub get
flutter analyze
flutter test
flutter build apk --release
flutter build appbundle --release
Paket	Lokasi output yang diharapkan
APK	build/app/outputs/flutter-apk/app-release.apk
AAB	build/app/outputs/bundle/release/app-release.aab
APK dapat digunakan untuk pengujian instalasi. AAB dengan signing yang benar digunakan untuk proses distribusi Google Play. File paket rilis belum dihasilkan atau diunggah pada penyusunan dokumen ini.

Release notes 2.0.2 (draf):
- Pilihan pengingat Notifikasi dan Alarm.
- Dukungan suara alarm berulang, getaran, Matikan dan Tunda 5 menit pada Android.
- Kompatibilitas model pengingat dengan data lama.
- Pengelolaan agenda, kebiasaan, target dan insight dalam lima menu utama.
Checklist publikasi
- [x] Identitas aplikasi, versi, framework dan dokumentasi source disusun.
- [x] Deskripsi singkat, deskripsi lengkap dan draf catatan rilis disiapkan.
- [x] Dokumentasi tampilan aplikasi dan draf kebijakan privasi disiapkan.
- [x] Langkah build dan daftar izin manifest didokumentasikan.
- [ ] Lengkapi identitas pengembang, email dukungan, ketentuan lisensi source dan atribusi pihak ketiga.
- [ ] Tetapkan application ID unik, ikon final dan signing release.
- [ ] Periksa target SDK serta kebutuhan izin sensitif pada build final, termasuk akses alarm layar penuh.
- [ ] Uji fitur pada perangkat Android, termasuk penolakan izin, layar terkunci dan perilaku saat aplikasi ditutup.
- [ ] Siapkan APK/AAB yang telah ditandatangani dan uji instalasinya.
- [ ] Siapkan aset store listing dari build aktual, kuesioner rating, target audiens, deklarasi iklan, dan Data Safety yang sesuai.
- [ ] Lengkapi serta terbitkan kebijakan privasi dan tautkan dari aplikasi serta listing.
- [ ] Unggah melalui Play Console, jalankan jalur pengujian yang diwajibkan untuk akun pengembang, lakukan perbaikan dan ajukan review.
- [ ] Publikasikan setelah seluruh persyaratan terpenuhi dan review platform disetujui.
Etika komunitas dan distribusi: materi promosi harus sesuai dengan fungsi sebenarnya; gunakan aset dan dependensi yang memiliki izin penggunaan yang sesuai; jangan masukkan kredensial atau data pribadi ke GitHub; hormati privasi pengguna serta pilihan izin perangkat. Arsip belum menyertakan berkas LICENSE terpisah sehingga lisensi distribusi source perlu ditentukan oleh pemegang hak. Repository publik tidak dengan sendirinya memberikan izin penggunaan ulang.
Pemetaan kriteria UAS
CPL 10 mencakup kemampuan merancang dan mengembangkan solusi komputasional untuk tantangan teknologi informasi dan komunikasi.
No.	Kriteria pada soal	Bobot	Bukti dalam dokumentasi
1	Mengembangkan aplikasi bergerak dengan bahasa dan framework sesuai perancangan tugas/UTS.	80%	Source Flutter/Dart, fitur, 12 tampilan, arsitektur, dependensi, instalasi dan rencana pengujian (Bagian 1).
2	Mempersiapkan dokumen publikasi aplikasi sesuai aturan dan ketentuan komunitas.	20%	Draf listing, materi visual, kebijakan privasi, daftar izin, prosedur build/signing, catatan rilis dan checklist kepatuhan (Bagian 2).
Dokumen ini menunjukkan implementasi yang ditemukan dalam source dan persiapan publikasi. Bobot tersebut berasal dari soal UAS, bukan klaim nilai yang telah diperoleh.
Referensi
- Flutter — Build and release an Android app
- Google Play Console — Prepare your app for review
- Google Play — Permissions and APIs that Access Sensitive Information
- Google Play — Developer Program Policies
- Source project WaitOn
WaitOn — All-in-One Life Management | Dokumentasi UAS Pemrograman Bergerak | v2.0.2