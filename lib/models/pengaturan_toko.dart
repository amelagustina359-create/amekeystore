import '../utils/toko_config.dart' as bawaan_toko;

/// Pengaturan toko yang diubah admin di aplikasi (dokumen `pengaturan/toko`).
class PengaturanToko {
  const PengaturanToko({
    required this.namaBank,
    required this.nomorRekening,
    required this.atasNama,
    required this.nomorWa,
  });

  /// Nilai awal dari `toko_config.dart` (masih placeholder sebelum diisi).
  factory PengaturanToko.bawaan() {
    return const PengaturanToko(
      namaBank: bawaan_toko.namaBank,
      nomorRekening: bawaan_toko.nomorRekening,
      atasNama: bawaan_toko.atasNamaRekening,
      nomorWa: bawaan_toko.nomorWaToko,
    );
  }

  factory PengaturanToko.fromMap(Map<String, dynamic>? map) {
    final awal = PengaturanToko.bawaan();
    String ambil(String kunci, String cadangan) {
      final nilai = (map?[kunci] as String?)?.trim();
      return (nilai == null || nilai.isEmpty) ? cadangan : nilai;
    }

    return PengaturanToko(
      namaBank: ambil('namaBank', awal.namaBank),
      nomorRekening: ambil('nomorRekening', awal.nomorRekening),
      atasNama: ambil('atasNama', awal.atasNama),
      nomorWa: ambil('nomorWa', awal.nomorWa),
    );
  }

  final String namaBank;
  final String nomorRekening;
  final String atasNama;

  /// Format internasional tanpa +, contoh 6281234567890. Boleh kosong.
  final String nomorWa;

  bool get rekeningSudahDiisi => !nomorRekening.startsWith('ISI');

  Map<String, dynamic> toMap() {
    return {
      'namaBank': namaBank,
      'nomorRekening': nomorRekening,
      'atasNama': atasNama,
      'nomorWa': nomorWa,
    };
  }
}
