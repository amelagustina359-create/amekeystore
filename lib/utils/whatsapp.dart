import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/pesanan.dart';
import 'teks_pesanan.dart';
import '../services/toko_service.dart';
import 'toko_config.dart' show tautanWaTokoCadangan;

/// Membuka WhatsApp. Mengembalikan false bila gagal dibuka.
Future<bool> _bukaWa(String nomor, String teks) async {
  final uri =
      nomor.isEmpty
          ? Uri.parse(tautanWaTokoCadangan)
          : Uri.parse('https://wa.me/$nomor?text=${Uri.encodeComponent(teks)}');
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}

/// Pembeli menghubungi toko dengan detail pesanan terisi otomatis.
Future<void> hubungiTokoViaWa(BuildContext context, Pesanan pesanan) async {
  final messenger = ScaffoldMessenger.of(context);
  final teks = teksPesananWa(pesanan);
  final nomorToko = (await TokoService.ambil()).nomorWa;
  if (nomorToko.isEmpty) {
    // Tautan pesan WhatsApp Business tidak membawa teks, jadi salin dulu.
    await Clipboard.setData(ClipboardData(text: teks));
  }
  final berhasil = await _bukaWa(nomorToko, teks);
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        !berhasil
            ? 'WhatsApp tidak dapat dibuka'
            : nomorToko.isEmpty
            ? 'Detail pesanan disalin. Tempel di chat WhatsApp.'
            : 'Membuka WhatsApp toko',
      ),
    ),
  );
}

/// Admin menghubungi pembeli.
Future<void> hubungiPembeliViaWa(BuildContext context, Pesanan pesanan) async {
  final messenger = ScaffoldMessenger.of(context);
  final teks =
      'Halo ${pesanan.namaPenerima}, ini AmeKey Store. '
      'Mengenai pesanan ${pesanan.nomorPesanan}.';
  final berhasil = await _bukaWa(normalisasiNomor(pesanan.noHp), teks);
  if (!berhasil) {
    messenger.showSnackBar(
      const SnackBar(content: Text('WhatsApp tidak dapat dibuka')),
    );
  }
}

/// Admin meminta pembeli mengisi QR Profil agar QR bisa dicetak.
Future<void> mintaQrViaWa(BuildContext context, Pesanan pesanan) async {
  final messenger = ScaffoldMessenger.of(context);
  final teks =
      'Halo ${pesanan.namaPenerima}, ini AmeKey Store. Untuk pesanan '
      '${pesanan.nomorPesanan}, mohon isi QR Profil di aplikasi (menu QR '
      'Profil) agar QR gantungan kuncimu bisa kami cetak. Terima kasih.';
  final berhasil = await _bukaWa(normalisasiNomor(pesanan.noHp), teks);
  if (!berhasil) {
    messenger.showSnackBar(
      const SnackBar(content: Text('WhatsApp tidak dapat dibuka')),
    );
  }
}
