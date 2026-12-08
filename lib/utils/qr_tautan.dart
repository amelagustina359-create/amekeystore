/// Halaman publik yang dibuka penemu saat memindai QR (GitHub Pages, folder docs/).
/// Ubah bila alamat GitHub Pages-mu berbeda.
const String alamatHalamanTemu =
    'https://amelagustina359-create.github.io/amekeystore/found.html';

/// Tautan yang disimpan di dalam QR Code satu pemilik.
String tautanTemu(String idProfil) => '$alamatHalamanTemu?id=$idProfil';
