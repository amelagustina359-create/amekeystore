/// Aturan validasi form. Mengembalikan pesan kesalahan, atau null bila valid.

String? validasiEmail(String? nilai) {
  final teks = (nilai ?? '').trim();
  if (teks.isEmpty) return 'Email wajib diisi';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(teks)) {
    return 'Format email tidak benar. Contoh: nama@email.com';
  }
  return null;
}

String? validasiSandi(String? nilai) {
  final teks = nilai ?? '';
  if (teks.isEmpty) return 'Kata sandi wajib diisi';
  if (teks.length < 6) return 'Kata sandi minimal 6 karakter';
  return null;
}

String? validasiNama(String? nilai) {
  final teks = (nilai ?? '').trim();
  if (teks.isEmpty) return 'Nama wajib diisi';
  if (teks.length < 3) return 'Nama minimal 3 karakter';
  return null;
}

String? validasiNoHp(String? nilai) {
  final teks = (nilai ?? '').trim();
  if (teks.isEmpty) return 'Nomor HP/WhatsApp wajib diisi';
  if (!RegExp(r'^[0-9]+$').hasMatch(teks)) {
    return 'Nomor HP hanya boleh berisi angka';
  }
  if (!RegExp(r'^(0|62)[0-9]{8,13}$').hasMatch(teks)) {
    return 'Nomor HP tidak valid. Contoh: 081234567890';
  }
  return null;
}

String? validasiAlamat(String? nilai) {
  final teks = (nilai ?? '').trim();
  if (teks.isEmpty) return 'Alamat pengiriman wajib diisi';
  if (teks.length < 10) {
    return 'Alamat terlalu singkat. Tulis lengkap beserta kecamatan/kota';
  }
  return null;
}

String? validasiHarga(String? nilai) {
  final teks = (nilai ?? '').trim();
  if (teks.isEmpty) return 'Harga wajib diisi';
  if (!RegExp(r'^[0-9]+$').hasMatch(teks)) {
    return 'Harga hanya boleh berisi angka';
  }
  if (int.parse(teks) <= 0) return 'Harga harus lebih dari 0';
  return null;
}

String? validasiNomorRekening(String? nilai) {
  final teks = (nilai ?? '').trim();
  if (teks.isEmpty) return 'Nomor rekening wajib diisi';
  if (!RegExp(r'^[0-9]{5,20}$').hasMatch(teks)) {
    return 'Nomor rekening hanya angka (5-20 digit)';
  }
  return null;
}
