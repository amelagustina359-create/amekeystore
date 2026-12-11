import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../models/pesanan.dart';
import '../services/pembayaran_service.dart';
import '../services/pesanan_service.dart';

/// Dialog admin: melihat bukti transfer lalu memverifikasi atau menolak.
Future<void> tampilkanBukti(BuildContext context, Pesanan pesanan) {
  final messenger = ScaffoldMessenger.of(context);

  Future<void> ubah(BuildContext dialog, String status) async {
    Navigator.pop(dialog);
    try {
      await PesananService.ubahStatusBayar(pesanan.id, status);
      messenger.showSnackBar(SnackBar(content: Text('Pembayaran: $status')));
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Status pembayaran gagal diubah')),
      );
    }
  }

  return showDialog<void>(
    context: context,
    builder:
        (dialog) => AlertDialog(
          title: Text('Bukti ${pesanan.nomorPesanan}'),
          content: FutureBuilder<Uint8List?>(
            future: PembayaranService.ambilBukti(pesanan.id),
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const SizedBox(
                  height: 80,
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              final bytes = snapshot.data;
              if (snapshot.hasError || bytes == null) {
                return const Text('Bukti belum diunggah atau gagal dimuat.');
              }
              return SingleChildScrollView(child: Image.memory(bytes));
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog),
              child: const Text('Tutup'),
            ),
            TextButton(
              onPressed: () => ubah(dialog, 'Ditolak'),
              child: const Text('Tolak'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(100, 44)),
              onPressed: () => ubah(dialog, 'Terverifikasi'),
              child: const Text('Verifikasi'),
            ),
          ],
        ),
  );
}
