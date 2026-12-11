import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../models/pesanan.dart';
import '../models/qr_profil.dart';
import '../screens/qr_profil_screen.dart';
import '../services/qr_service.dart';
import '../utils/app_theme.dart';
import '../utils/qr_tautan.dart';
import '../utils/whatsapp.dart';

/// Dialog QR besar untuk dicetak atau di-screenshot.
void tampilkanQrDialog(BuildContext context, QrProfil p) {
  showDialog<void>(
    context: context,
    builder:
        (dialog) => AlertDialog(
          title: Text(p.nama),
          content: SizedBox(
            width: 300,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                QrImageView(
                  data: tautanTemu(p.id),
                  size: 260,
                  backgroundColor: Colors.white,
                ),
                const SizedBox(height: 8),
                SelectableText(
                  tautanTemu(p.id),
                  style: const TextStyle(fontSize: 11),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(dialog);
                await Clipboard.setData(ClipboardData(text: tautanTemu(p.id)));
                messenger.showSnackBar(
                  const SnackBar(content: Text('Tautan QR disalin')),
                );
              },
              child: const Text('Salin tautan'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialog),
              child: const Text('Tutup'),
            ),
          ],
        ),
  );
}

/// Untuk admin: QR milik pembeli pesanan ini (bisa langsung dicetak).
class QrAdminPesanan extends StatelessWidget {
  const QrAdminPesanan({super.key, required this.pesanan});

  final Pesanan pesanan;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<QrProfil?>(
      future: QrService.profilPemilik(pesanan.userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Text('QR Profil: memeriksa...');
        }
        if (snapshot.hasError) {
          return const Text('QR Profil: gagal dimuat');
        }
        final qr = snapshot.data;
        if (qr != null && qr.aktif) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('QR Profil: aktif (${qr.nama})'),
              const SizedBox(height: 4),
              OutlinedButton.icon(
                onPressed: () => tampilkanQrDialog(context, qr),
                icon: const Icon(Icons.qr_code_2),
                label: const Text('Tampilkan QR untuk dicetak'),
              ),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'QR Profil: belum diisi pembeli',
              style: TextStyle(color: Color(0xFFE65100)),
            ),
            const SizedBox(height: 4),
            OutlinedButton.icon(
              onPressed: () => mintaQrViaWa(context, pesanan),
              icon: const Icon(Icons.chat_outlined),
              label: const Text('Minta pembeli isi QR via WhatsApp'),
            ),
          ],
        );
      },
    );
  }
}

/// Untuk pembeli: pengingat mengisi QR Profil bila belum aktif.
class QrPembeliPesanan extends StatelessWidget {
  const QrPembeliPesanan({super.key, required this.pesanan});

  final Pesanan pesanan;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QrProfil?>(
      stream: QrService.profilSaya(pesanan.userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox.shrink();
        }
        final qr = snapshot.data;
        if (qr != null && qr.aktif) {
          return const Text(
            'QR Profil: aktif',
            style: TextStyle(color: warnaUtama, fontWeight: FontWeight.w600),
          );
        }
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: warnaMint,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'QR Profil belum diisi. Isi agar QR gantungan kuncimu bisa '
                'dicetak oleh toko.',
              ),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const QrProfilScreen(),
                    ),
                  );
                },
                child: const Text('Isi QR Profil'),
              ),
            ],
          ),
        );
      },
    );
  }
}
