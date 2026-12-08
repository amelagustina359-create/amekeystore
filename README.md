# AmeKey Store

Aplikasi toko **gantungan kunci pintar berbasis QR Code**. Fitur utamanya bukan hanya jual-beli: setiap AmeKey punya QR unik yang mengarah ke profil pemilik, sehingga penemu barang yang hilang dapat menghubungi pemiliknya, hanya dengan data yang pemilik izinkan.

| | |
|---|---|
| **Nama aplikasi** | AmeKey Store |
| **Nama mahasiswa** | Amelia Agustina |
| **NIM** | 701240083 |
| **Kelas** | SI 5C |

## Deskripsi

AmeKey adalah gantungan kunci akrilik dengan QR Code personal. Tersedia produk **Standar** (5 pilihan warna) dan **Custom** (4 bentuk, 8 warna, dengan nama/inisial, gambar, atau pesan sesuai permintaan).

## Tujuan Pembuatan Aplikasi

Memenuhi tugas UAS Mobile Programming dengan membangun aplikasi toko yang memiliki login berperan, penyimpanan transaksi permanen, pembayaran transfer manual dengan verifikasi admin, pemesanan lewat WhatsApp, dan QR Profil pemilik yang menjaga privasi.

## Fitur Pembeli

- Daftar akun, masuk, dan keluar. Sesi login otomatis dipulihkan saat aplikasi dibuka kembali.
- Katalog produk (dari Firestore, dikelola admin) dengan filter Semua / Standar / Custom, serta detail produk (foto, kategori, harga, deskripsi, warna, bentuk).
- Keranjang dan checkout dengan validasi (nama, nomor HP hanya angka, alamat), catatan custom, tanggal yang diinginkan, ringkasan, dan konfirmasi.
- **Pembayaran transfer manual:** melihat rekening tujuan, mengunggah foto bukti transfer, dan memantau status (Belum Bayar, Menunggu Verifikasi, Terverifikasi, Ditolak).
- **Pemesanan via WhatsApp:** tombol hubungi toko dengan detail pesanan (nomor, produk, total, penerima, alamat, catatan) terisi otomatis.
- Riwayat transaksi permanen; pembeli hanya melihat transaksinya sendiri.
- **QR Profil:** pemilik mengisi nama, pesan, dan nomor WhatsApp, memberi persetujuan, lalu QR aktif.

## Fitur Admin

- **Kelola produk:** tambah, ubah, dan hapus produk (foto dari galeri atau alamat gambar) yang tersimpan di Firestore, serta impor katalog awal Tahap 1 satu kali.
- **Pengaturan toko:** mengisi rekening tujuan transfer dan nomor WhatsApp toko langsung dari aplikasi.
- Melihat seluruh transaksi dari semua pembeli dan mengubah status pesanan.
- Melihat bukti transfer, lalu memverifikasi atau menolak pembayaran.
- Menghubungi pembeli lewat WhatsApp.

## Privasi QR Profil

- QR **tidak aktif** sebelum pemilik mencentang persetujuan; tanpa persetujuan data tidak bisa disimpan.
- Hanya nama, pesan, dan nomor WhatsApp (opsional) yang dapat tampil. Alamat dan data akun tidak pernah ditampilkan.
- QR berisi ID acak yang sulit ditebak dan penemu hanya dapat membuka satu profil; daftar profil tidak dapat ditelusuri.
- Pemilik dapat menonaktifkan QR kapan saja; persetujuan dicabut dan data pada QR dihapus.

## Cara Kerja QR

1. Pemilik mengisi data dan memberi persetujuan di menu QR Profil.
2. Aplikasi membuat QR yang berisi tautan ke halaman `docs/found.html` (GitHub Pages).
3. Penemu memindai QR dengan kamera HP biasa, tanpa perlu aplikasi, lalu melihat data yang diizinkan dan tombol WhatsApp ke pemilik.

## Teknologi yang Digunakan

- Flutter dan Dart (Material 3), berjalan di **Android dan Web (Chrome)** dengan tampilan responsif
- Firebase Authentication dan Cloud Firestore
- Paket (semua mendukung Android dan Web): `http`, `qr_flutter`, `image_picker`, `image`, `url_launcher`
- GitHub Pages (halaman publik penemu) dan GitHub Actions (format, analyze, test, build APK)

## Struktur Folder Proyek

```
amekeystore/
├── .github/workflows/build-apk.yml   # CI: format, analyze, test, build APK
├── api/                              # katalog awal products.json dan foto produk (untuk impor)
├── assets/images/logo.png            # logo AmeKey (juga ikon aplikasi)
├── docs/found.html                   # halaman publik hasil pindai QR
├── lib/
│   ├── main.dart
│   ├── firebase_options.dart         # konfigurasi Firebase Android + Web
│   ├── models/                       # Produk, KeranjangItem, Pesanan, QrProfil
│   ├── providers/                    # KeranjangProvider
│   ├── services/                     # auth, produk, pesanan, pembayaran, qr, toko
│   ├── screens/                      # login, beranda, detail, keranjang,
│   │                                 # checkout, pembayaran, riwayat, qr, admin
│   ├── widgets/                      # PesananCard, dialog bukti
│   └── utils/                        # tema, format, validator, toko_config, whatsapp
├── test/                             # pengujian unit dan widget
├── tool/setup_android.dart           # menyiapkan folder android dan web
├── firestore.rules                   # aturan keamanan Firestore
├── analysis_options.yaml
└── pubspec.yaml
```

## Cara Instalasi dan Menjalankan

Ikuti `PANDUAN_TAHAP2.md` secara berurutan. Ringkasnya:

```bash
dart run tool/setup_android.dart   # membuat folder android dan web
flutter pub get
flutter run                        # Android
flutter run -d chrome              # Web
flutter build web
flutter build apk --release
```

Sebelum dipakai, isi `lib/firebase_options.dart` dan `PROJECT_ID` di `docs/found.html`. Setelah login sebagai admin, isi Pengaturan Toko (rekening dan WhatsApp) dan impor katalog awal.

## Tautan

- Repository GitHub: https://github.com/amelagustina359-create/amekeystore
- Video demonstrasi: _[ISI TAUTAN VIDEO SETELAH TERSEDIA]_
- Unduh APK: _[ISI TAUTAN APK SETELAH TERSEDIA]_

## Screenshot

_[Tambahkan screenshot hasil run: login, beranda, detail produk, keranjang, checkout, pembayaran, riwayat, QR Profil, halaman penemu, halaman admin]_
