# WaitOn Flutter — Aplikasi Android di VS Code

Konversi fitur utama dari ZIP Laravel WaitOn menjadi **aplikasi Flutter native offline** (bukan WebView). Data aplikasi disimpan di perangkat dengan `shared_preferences`, bukan di database Laravel. Fitur: dashboard, CRUD aktivitas, prioritas/kategori, jadwal, tunda, wishlist dan jadwalkan, agenda, timer fokus 2/5/15 menit, statistik, notifikasi lokal dengan suara bawaan perangkat.

## Cara menjalankan di Windows + VS Code
1. Instal Flutter SDK, Android SDK (Android Studio), dan ekstensi Flutter/Dart VS Code.
2. Ekstrak ZIP ini, lalu buka folder `WaitOn_Flutter` di VS Code.
3. Buka Terminal dan jalankan:
   ```powershell
   flutter doctor
   flutter create --platforms=android .
   flutter pub get
   flutter run
   ```
4. Pilih emulator Android atau ponsel dengan USB debugging aktif.
5. Untuk APK: `flutter build apk --release`; file di `build/app/outputs/flutter-apk/app-release.apk`.

## Pengaturan Android penting
Sesudah `flutter create --platforms=android .`, buka `android/app/src/main/AndroidManifest.xml` dan tambahkan izin ini **di dalam elemen `<manifest>` dan di luar `<application>`**:
```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
```
Tambahkan receiver sesuai dokumentasi flutter_local_notifications versi 18 jika ingin notifikasi tetap terjadwal setelah restart perangkat. Versi ini menggunakan jadwal inexact (dapat terlambat karena penghematan baterai), dan suara notifikasi bawaan Android, **bukan** alarm yang terus berulang seperti pada halaman Laravel. Untuk alarm tepat waktu dan berulang saat aplikasi tertutup dibutuhkan konfigurasi Android lebih lanjut dan pengujian pada perangkat nyata.

## Perbedaan dari Laravel
- Flutter tidak menjalankan kode PHP/Blade. Ini implementasi ulang layar dan logika inti, bukan konversi otomatis.
- Tidak ada sinkronisasi ke database Laravel; data Laravel lama tidak otomatis masuk ke aplikasi.
- Kalender berupa daftar agenda terurut (belum grid kalender bulanan).
- Timer fokus tetap berjalan selama aplikasi aktif; tidak dijamin tetap akurat bila aplikasi dimatikan paksa.
- Belum ada login dan akun multiuser.

## Catatan verifikasi
Flutter SDK tidak tersedia di lingkungan penyusunan file ini sehingga `flutter pub get`, build, dan pengujian APK **belum dijalankan**. Bila Flutter versi Anda mengeluarkan error dependensi atau Android Gradle, kirim output terminal untuk penyesuaian.
