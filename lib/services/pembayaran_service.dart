import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/pesanan.dart';

/// Batas ukuran foto bukti (byte) agar muat di dokumen Firestore (maks 1 MiB).
const int batasBuktiByte = 650000;

/// Bukti transfer disimpan sebagai teks base64 di koleksi `bukti_bayar`
/// (id dokumen = id pesanan), terpisah dari pesanan agar daftar tetap ringan.
class PembayaranService {
  PembayaranService._();

  static FirebaseFirestore get _db => FirebaseFirestore.instance;

  static Future<void> unggahBukti({
    required Pesanan pesanan,
    required Uint8List bytes,
  }) {
    final batch = _db.batch();
    batch.set(_db.collection('bukti_bayar').doc(pesanan.id), {
      'ownerId': pesanan.userId,
      'gambarBase64': base64Encode(bytes),
      'diunggahPada': Timestamp.now(),
    });
    batch.update(_db.collection('orders').doc(pesanan.id), {
      'statusBayar': 'Menunggu Verifikasi',
    });
    return batch.commit();
  }

  static Future<Uint8List?> ambilBukti(String idPesanan) async {
    final dok = await _db.collection('bukti_bayar').doc(idPesanan).get();
    final teks = dok.data()?['gambarBase64'] as String?;
    return teks == null ? null : base64Decode(teks);
  }
}
