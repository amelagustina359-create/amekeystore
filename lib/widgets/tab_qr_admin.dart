import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../models/qr_profil.dart';
import '../services/qr_service.dart';
import '../utils/app_theme.dart';
import '../utils/format.dart';
import '../utils/qr_tautan.dart';

/// Tab admin: daftar QR Profil aktif milik pembeli, agar penjual dapat
/// menampilkan dan mencetak QR untuk gantungan kunci.
class TabQrAdmin extends StatelessWidget {
  const TabQrAdmin({super.key});

  Future<void> _salin(BuildContext context, QrProfil p) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: tautanTemu(p.id)));
    messenger.showSnackBar(const SnackBar(content: Text('Tautan QR disalin')));
  }

  void _tampilkan(BuildContext context, QrProfil p) {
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
                onPressed: () => _salin(context, p),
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

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<QrProfil>>(
      stream: QrService.semuaAktif(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Data QR gagal dimuat.'));
        }
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: warnaUtama),
          );
        }
        final daftar = snapshot.data!;
        if (daftar.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Belum ada QR aktif. QR muncul setelah pembeli mengisi '
                'QR Profil dan menyetujuinya.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: daftar.length + 1,
          itemBuilder: (context, i) {
            if (i == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  'QR aktif: ${daftar.length}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              );
            }
            final p = daftar[i - 1];
            return Card(
              color: Colors.white,
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.nama,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: warnaGelap,
                      ),
                    ),
                    FutureBuilder<String>(
                      future: QrService.emailPemilik(p.ownerId),
                      builder:
                          (context, email) =>
                              Text('Akun: ${email.data ?? '...'}'),
                    ),
                    if (p.noWa.isNotEmpty) Text('WhatsApp: ${p.noWa}'),
                    if (p.pesan.isNotEmpty) Text('Pesan: ${p.pesan}'),
                    if (p.persetujuanPada != null)
                      Text('Persetujuan: ${formatTanggal(p.persetujuanPada!)}'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(150, 44),
                          ),
                          onPressed: () => _tampilkan(context, p),
                          icon: const Icon(Icons.qr_code_2),
                          label: const Text('Tampilkan QR'),
                        ),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(150, 44),
                          ),
                          onPressed: () => _salin(context, p),
                          icon: const Icon(Icons.copy),
                          label: const Text('Salin tautan'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
