/// Nilai awal (cadangan) pengaturan toko. Rekening dan WhatsApp toko sebaiknya
/// diisi admin lewat menu Pengaturan Toko di aplikasi, bukan dengan mengubah
/// berkas ini.

/// Nomor WhatsApp toko, format internasional tanpa tanda +
/// (contoh: 6281234567890). Bila kosong, aplikasi memakai [tautanWaTokoCadangan].
const String nomorWaToko = '';

/// Tautan WhatsApp Business AmeKey (dari situs AmeKey). Dipakai bila
/// [nomorWaToko] kosong; detail pesanan disalin agar bisa ditempel di chat.
const String tautanWaTokoCadangan = 'https://wa.me/message/7HOCJWQFYP7NA1';

/// Rekening tujuan transfer manual.
const String namaBank = 'ISI NAMA BANK ATAU E-WALLET';
const String nomorRekening = 'ISI NOMOR REKENING';
const String atasNamaRekening = 'ISI NAMA PEMILIK REKENING';

/// True bila rekening sudah diisi.
bool get rekeningSudahDiisi => !nomorRekening.startsWith('ISI');
