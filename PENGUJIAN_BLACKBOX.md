# Pengujian Black-Box AmeKey Store

Kolom **Hasil Aktual** dan **Status** diisi setelah pengujian dilakukan langsung di aplikasi (Lulus / Tidak Lulus).

Pengujian dilakukan pada Android dan Chrome.

Persiapan: satu akun pembeli, satu akun admin (peran `admin` di Firestore), rekening dan WhatsApp toko sudah diisi di `toko_config.dart`.

| No. | Skenario Pengujian | Hasil yang Diharapkan | Hasil Aktual | Status |
|---|---|---|---|---|
| 1 | Login pembeli dengan data benar | Berhasil masuk dan tampil beranda produk | Diisi setelah pengujian | Diisi |
| 2 | Login dengan data salah | Pesan kesalahan muncul dan tidak masuk | Diisi setelah pengujian | Diisi |
| 3 | Melihat detail produk | Foto, nama, kategori, harga, deskripsi, warna, dan bentuk (produk Custom) tampil lengkap | Diisi setelah pengujian | Diisi |
| 4 | Menambahkan produk Custom ke keranjang | Produk masuk keranjang dengan warna, bentuk, jumlah, dan total yang benar | Diisi setelah pengujian | Diisi |
| 5 | Checkout dengan nomor HP tidak valid (mis. `0812`) | Pesan kesalahan muncul dan pesanan tidak terkirim | Diisi setelah pengujian | Diisi |
| 6 | Checkout dengan data valid | Pesanan tersimpan dan konfirmasi berisi nomor pesanan tampil | Diisi setelah pengujian | Diisi |
| 7 | Riwayat transaksi setelah aplikasi ditutup dan dibuka kembali | Pengguna tetap login dan riwayat tetap tampil | Diisi setelah pengujian | Diisi |
| 8 | Admin mengubah status pesanan | Status berubah dan pembeli melihat status baru di riwayatnya | Diisi setelah pengujian | Diisi |
| 9 | Pembeli mencoba mengakses halaman admin | Pembeli tidak mendapat halaman admin dan hanya melihat transaksinya sendiri | Diisi setelah pengujian | Diisi |
| 10 | Pembeli mengunggah bukti transfer | Status pembayaran menjadi Menunggu Verifikasi | Diisi setelah pengujian | Diisi |
| 11 | Admin memverifikasi pembayaran | Status pembayaran menjadi Terverifikasi dan terlihat oleh pembeli | Diisi setelah pengujian | Diisi |
| 12 | Tombol hubungi toko via WhatsApp | WhatsApp terbuka (atau detail tersalin) dengan nomor pesanan, produk, total, dan alamat | Diisi setelah pengujian | Diisi |
| 13 | Mengaktifkan QR Profil tanpa mencentang persetujuan | QR tidak aktif dan muncul pesan agar mencentang persetujuan | Diisi setelah pengujian | Diisi |
| 14 | Mengaktifkan QR Profil dengan persetujuan | QR tampil dan tanggal persetujuan tercatat | Diisi setelah pengujian | Diisi |
| 15 | Penemu memindai QR aktif | Halaman penemu hanya menampilkan data yang diizinkan, tanpa alamat | Diisi setelah pengujian | Diisi |
| 16 | Pemilik menonaktifkan QR lalu QR dipindai | Halaman menampilkan "QR ini tidak aktif" tanpa data pemilik | Diisi setelah pengujian | Diisi |
| 17 | Menjalankan aplikasi di Chrome (`flutter run -d chrome`) lalu mengulang alur login, katalog, checkout, pembayaran, riwayat, dan QR Profil | Seluruh fitur utama berfungsi sama seperti di Android | Diisi setelah pengujian | Diisi |
| 18 | Membuka aplikasi di Chrome dengan lebar jendela HP, tablet, dan laptop | Tampilan menyesuaikan: jumlah kolom produk berubah dan isi tidak melebar berlebihan | Diisi setelah pengujian | Diisi |
| 19 | Mengunggah bukti transfer dari Chrome | Foto terpilih, terkirim, dan status menjadi Menunggu Verifikasi | Diisi setelah pengujian | Diisi |
| 20 | Admin menambah produk baru (dengan foto dari galeri) | Produk tersimpan di Firestore dan langsung tampil di katalog pembeli | Diisi setelah pengujian | Diisi |
| 21 | Admin mengubah harga atau deskripsi produk | Perubahan tampil di katalog dan detail produk | Diisi setelah pengujian | Diisi |
| 22 | Admin menghapus produk | Produk hilang dari katalog pembeli | Diisi setelah pengujian | Diisi |
| 23 | Admin mengisi rekening dan WhatsApp di Pengaturan Toko | Rekening tampil di layar pembayaran pembeli dan tombol WhatsApp memakai nomor toko | Diisi setelah pengujian | Diisi |
| 24 | Pembeli mencoba menambah atau mengubah produk | Tidak ada menu produk untuk pembeli dan perubahan ditolak oleh aturan Firestore | Diisi setelah pengujian | Diisi |
