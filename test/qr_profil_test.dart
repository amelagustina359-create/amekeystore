import 'package:amekeystore/models/qr_profil.dart';
import 'package:amekeystore/utils/qr_tautan.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('toMap lalu fromMap menghasilkan data yang sama', () {
    final asli = QrProfil(
      id: 'qr123',
      ownerId: 'uid1',
      aktif: true,
      persetujuan: true,
      persetujuanPada: DateTime(2026, 12, 7, 10),
      nama: 'Amelia',
      pesan: 'Tolong hubungi saya',
      noWa: '081234567890',
    );

    final salinan = QrProfil.fromMap('qr123', asli.toMap());

    expect(salinan.ownerId, 'uid1');
    expect(salinan.aktif, true);
    expect(salinan.persetujuan, true);
    expect(salinan.persetujuanPada, DateTime(2026, 12, 7, 10));
    expect(salinan.nama, 'Amelia');
    expect(salinan.noWa, '081234567890');
  });

  test('dokumen kosong dianggap nonaktif dan tanpa persetujuan', () {
    final p = QrProfil.fromMap('x', {});
    expect(p.aktif, false);
    expect(p.persetujuan, false);
    expect(p.persetujuanPada, isNull);
    expect(p.nama, isEmpty);
  });

  test('tautan QR memuat id profil', () {
    expect(tautanTemu('qr123'), '$alamatHalamanTemu?id=qr123');
    expect(tautanTemu('qr123'), startsWith('https://'));
  });
}
