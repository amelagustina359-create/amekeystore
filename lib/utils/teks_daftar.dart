/// Memecah teks "Pink, Biru, Hijau" menjadi daftar bersih tanpa duplikat.
List<String> pisahDaftar(String teks) {
  final hasil = <String>[];
  for (final bagian in teks.split(',')) {
    final item = bagian.trim();
    if (item.isNotEmpty && !hasil.contains(item)) hasil.add(item);
  }
  return hasil;
}
