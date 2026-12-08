/// Mengubah bilangan menjadi teks rupiah, misalnya 15000 menjadi "Rp15.000".
String formatRupiah(int nilai) {
  final teks = nilai.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < teks.length; i++) {
    if (i > 0 && (teks.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(teks[i]);
  }
  final tanda = nilai < 0 ? '-' : '';
  return '${tanda}Rp$buffer';
}

String _dua(int n) => n.toString().padLeft(2, '0');

/// Contoh: 07/12/2026.
String formatTanggal(DateTime t) => '${_dua(t.day)}/${_dua(t.month)}/${t.year}';

/// Contoh: 07/12/2026 14:05.
String formatTanggalJam(DateTime t) =>
    '${formatTanggal(t)} ${_dua(t.hour)}:${_dua(t.minute)}';

/// Contoh: 20261207 (dipakai pada nomor pesanan).
String kodeTanggal(DateTime t) => '${t.year}${_dua(t.month)}${_dua(t.day)}';
