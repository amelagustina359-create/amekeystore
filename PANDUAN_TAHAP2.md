# Panduan Menyiapkan AmeKey Store (Android dan Web)

Zip ini berisi `pubspec.yaml`, kode, tes, aturan Firestore, workflow CI, dan halaman penemu QR. Folder `android/` dan `web/` dibuat oleh Flutter di komputermu (bukan ditulis tangan) agar cocok dengan versi Flutter yang kamu pakai. Cadangkan proyek lamamu lebih dulu. Bila proyek lamamu sudah punya `pubspec.yaml`, gabungkan manual dependensi dan bagian `flutter:` dari file di zip ini, jangan ditimpa.

## 1. Folder Android dan Web

Dari folder proyek:

```bash
dart run tool/setup_android.dart
```

Skrip ini menjalankan `flutter create --platforms=android,web` (bila folder belum ada), lalu mengatur:

- nama aplikasi **AmeKey Store** (Android, judul dan manifest Web),
- izin **INTERNET** Android (APK release tidak punya izin ini secara bawaan),
- `minSdk = 23`,
- ikon Android dan ikon/favicon Web dari `assets/images/logo.png` (`flutter_launcher_icons`).

Package name Android yang dihasilkan: `com.amekey.amekeystore`. Bila ada langkah yang gagal otomatis, skrip mencetak daftar yang harus kamu kerjakan manual.

## 2. Firebase untuk Android dan Web

1. Firebase Console: buat proyek.
2. Tambahkan aplikasi **Android** (package name `com.amekey.amekeystore`) dan aplikasi **Web**.
3. Isi `lib/firebase_options.dart` dengan nilai dari Project settings > Your apps. Untuk Web, salin dari `firebaseConfig`. Untuk Android, dari `google-services.json`: `apiKey` = `current_key`, `appId` = `mobilesdk_app_id`, `messagingSenderId` = `project_number`, `projectId` = `project_id`. Alternatifnya jalankan `dart pub global activate flutterfire_cli` lalu `flutterfire configure --platforms=android,web`, yang menimpa berkas itu otomatis.
4. Authentication: aktifkan **Email/Password**. Bila web di-hosting di domain sendiri, tambahkan domain itu di Authentication > Settings > Authorized domains (`localhost` sudah termasuk).
5. Firestore Database: buat database, buka tab **Rules**, tempel isi `firestore.rules`, lalu **Publish**.
6. Bukti transfer disimpan di Firestore, jadi **Firebase Storage tidak diperlukan**.

Sebelum `firebase_options.dart` diisi, aplikasi menampilkan layar petunjuk, bukan crash.

## 3. Isi katalog dan data toko (dari aplikasi, sebagai admin)

Setelah menjadi admin (langkah 5):

1. Tab **Produk** > **Impor katalog awal** menyalin 9 produk Tahap 1 dari GitHub ke Firestore (cukup sekali). Setelah itu gunakan **Tambah Produk**, ikon ubah, dan ikon hapus untuk mengelola katalog.
2. Ikon toko di pojok atas > **Pengaturan Toko**: isi nama bank, nomor rekening, atas nama, dan WhatsApp toko. Sebelum diisi, layar pembayaran menampilkan "Rekening toko belum diatur".

## 4. Halaman penemu QR (GitHub Pages)

1. Di `docs/found.html`, ganti `ISI_PROJECT_ID_FIREBASE` dengan Project ID Firebase-mu.
2. Push ke GitHub, lalu Settings > Pages > Deploy from a branch > `main` dan folder `/docs`.
3. Pastikan alamatnya sama dengan `alamatHalamanTemu` di `lib/utils/qr_tautan.dart`.
4. Uji: aktifkan QR di aplikasi, buka tautan QR di browser HP.

Jangan menaruh hasil `flutter build web` di folder `docs/`; itu hanya untuk halaman penemu.

## 5. Akun admin

Daftar satu akun lewat aplikasi, buka Firestore Console, dokumen `users/{uid akun itu}`, ubah field `role` dari `pembeli` menjadi `admin`. Keluar lalu masuk lagi.

## 6. Menjalankan dan membangun

```bash
flutter pub get
flutter run                 # Android (emulator/HP)
flutter run -d chrome       # Web
flutter build web
flutter build apk --release
```

Catatan Web: sesi login dan data Firestore tersimpan di server, jadi riwayat tetap tampil setelah tab ditutup selama ada internet. Tombol WhatsApp dan salin tautan memerlukan HTTPS atau `localhost`.

## 7. Pemeriksaan kode

```bash
dart format lib test
flutter analyze
flutter test
```

Commit `pubspec.lock` setelah `flutter pub get` pertama berhasil. Workflow GitHub Actions membuat folder `android/` dan `web/` bila belum ada di repository, lalu menjalankan langkah yang sama, membangun APK dan Web, dan mengunggah keduanya sebagai artifact. Lebih baik tetap commit folder `android/` dan `web/` dari komputermu.
