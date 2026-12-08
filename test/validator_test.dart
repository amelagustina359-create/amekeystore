import 'package:amekeystore/utils/validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('validasiNoHp', () {
    test('wajib diisi', () {
      expect(validasiNoHp(''), 'Nomor HP/WhatsApp wajib diisi');
      expect(validasiNoHp(null), 'Nomor HP/WhatsApp wajib diisi');
    });

    test('hanya menerima angka', () {
      expect(validasiNoHp('0812abc4567'), 'Nomor HP hanya boleh berisi angka');
    });

    test('menolak nomor terlalu pendek atau salah awalan', () {
      expect(validasiNoHp('0812'), isNotNull);
      expect(validasiNoHp('9912345678901'), isNotNull);
    });

    test('menerima nomor yang benar', () {
      expect(validasiNoHp('081234567890'), isNull);
      expect(validasiNoHp('6281234567890'), isNull);
    });
  });

  group('validasiNama dan validasiAlamat', () {
    test('nama wajib diisi', () {
      expect(validasiNama('  '), 'Nama wajib diisi');
      expect(validasiNama('Amelia'), isNull);
    });

    test('alamat wajib diisi dan cukup lengkap', () {
      expect(validasiAlamat(''), 'Alamat pengiriman wajib diisi');
      expect(validasiAlamat('Jl. A'), isNotNull);
      expect(validasiAlamat('Jl. Lintas Jambi No. 12, Muaro Jambi'), isNull);
    });
  });

  group('validasiEmail dan validasiSandi', () {
    test('email', () {
      expect(validasiEmail(''), 'Email wajib diisi');
      expect(validasiEmail('bukan-email'), isNotNull);
      expect(validasiEmail('a@b.com'), isNull);
    });

    test('kata sandi', () {
      expect(validasiSandi(''), 'Kata sandi wajib diisi');
      expect(validasiSandi('123'), 'Kata sandi minimal 6 karakter');
      expect(validasiSandi('123456'), isNull);
    });
  });
}
