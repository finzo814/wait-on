# WaitOn Flutter — Pengembangan Fitur

Fitur asli tetap tersedia: dashboard, aktivitas, wishlist, kalender, fokus, pengingat Android.

## Fitur baru
- **Energy-Based Task:** pilih energi Rendah/Sedang/Tinggi; rekomendasi memakai prioritas aktivitas.
- **Activity Timeline:** otomatis mencatat pembuatan, perubahan, penundaan, penyelesaian, dan penghapusan aktivitas. Riwayat mulai dicatat sejak versi ini digunakan.
- **Quick Capture:** tambah tugas hanya dengan judul, tanpa formulir panjang.
- **Future Me Message:** pesan terkunci sampai tanggal pilihan, dibuka otomatis saat pengguna membuka aplikasi pada/ setelah tanggal tersebut. Pesan disimpan offline; **tidak ada push notification untuk pesan ini**.
- **Memory Games:** Memory Match, Remember the Number, Pattern Recall, Word Recall. Skor tertinggi tersimpan offline.

Akses melalui kartu **Ruang Aktivitas & Memory Games** di dashboard atau tombol ikon otak.

## Menjalankan
```sh
flutter pub get
flutter run -d chrome
```
Untuk Android gunakan `flutter run -d <device_id>`.

## Penyimpanan
Semua data memakai shared_preferences pada perangkat/browser masing-masing; tidak tersinkron antar perangkat.

## Catatan pengujian
Source sudah diperiksa secara statis pada lingkungan pembuatan ZIP, tetapi Flutter SDK tidak tersedia di lingkungan ini sehingga `flutter analyze`/`flutter run` belum dijalankan. Jika muncul kesalahan kompatibilitas paket, kirim keluaran terminal.
