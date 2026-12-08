import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../models/pengaturan_toko.dart';
import '../models/pesanan.dart';
import '../services/pembayaran_service.dart';
import '../services/pesanan_service.dart';
import '../services/toko_service.dart';
import '../utils/app_theme.dart';
import '../utils/format.dart';
import '../utils/kompres_gambar.dart';
import '../utils/whatsapp.dart';
import '../widgets/halaman_scaffold.dart';

/// Pembayaran transfer manual: rekening tujuan, unggah bukti, dan status
/// verifikasi dari admin.
class PembayaranScreen extends StatefulWidget {
  const PembayaranScreen({super.key, required this.pesananId});

  final String pesananId;

  @override
  State<PembayaranScreen> createState() => _PembayaranScreenState();
}

class _PembayaranScreenState extends State<PembayaranScreen> {
  final Stream<PengaturanToko> _toko = TokoService.pantau();
  Uint8List? _bukti;
  bool _mengirim = false;
  String? _error;

  Future<void> _pilihFoto() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        imageQuality: 70,
      );
      if (file == null) return;
      final asli = await file.readAsBytes();
      final bytes = kompresBukti(asli);
      if (!mounted) return;
      if (bytes.length > batasBuktiByte) {
        setState(() => _error = 'Ukuran foto terlalu besar. Pilih foto lain.');
        return;
      }
      setState(() {
        _bukti = bytes;
        _error = null;
      });
    } catch (_) {
      if (mounted) setState(() => _error = 'Foto gagal dibuka. Coba lagi.');
    }
  }

  Future<void> _kirim(Pesanan pesanan) async {
    final bukti = _bukti;
    if (bukti == null) {
      setState(() => _error = 'Pilih foto bukti transfer terlebih dahulu.');
      return;
    }
    setState(() {
      _mengirim = true;
      _error = null;
    });
    try {
      await PembayaranService.unggahBukti(pesanan: pesanan, bytes: bukti);
      if (mounted) setState(() => _bukti = null);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Bukti belum terkirim. Periksa internet.');
      }
    } finally {
      if (mounted) setState(() => _mengirim = false);
    }
  }

  Future<void> _salin(String teks, String label) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: teks));
    messenger.showSnackBar(SnackBar(content: Text('$label disalin')));
  }

  @override
  Widget build(BuildContext context) {
    return HalamanScaffold(
      appBar: AppBar(title: const Text('Pembayaran')),
      body: StreamBuilder<Pesanan?>(
        stream: PesananService.pantau(widget.pesananId),
        builder: (context, snapshot) {
          final p = snapshot.data;
          if (p == null) {
            return const Center(
              child: CircularProgressIndicator(color: warnaUtama),
            );
          }
          final bisaUnggah =
              p.statusBayar == 'Belum Bayar' || p.statusBayar == 'Ditolak';
          return StreamBuilder<PengaturanToko>(
            stream: _toko,
            builder: (context, tokoSnap) {
              final toko = tokoSnap.data ?? PengaturanToko.bawaan();
              return SafeArea(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(
                      p.nomorPesanan,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: warnaGelap,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('Status pembayaran: ${p.statusBayar}'),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: warnaMint,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Transfer ke rekening',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          if (toko.rekeningSudahDiisi) ...[
                            Text(toko.namaBank),
                            Text(
                              toko.nomorRekening,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: warnaGelap,
                              ),
                            ),
                            Text('a.n. ${toko.atasNama}'),
                            TextButton.icon(
                              onPressed:
                                  () => _salin(
                                    toko.nomorRekening,
                                    'Nomor rekening',
                                  ),
                              icon: const Icon(Icons.copy, size: 18),
                              label: const Text('Salin nomor rekening'),
                            ),
                          ] else
                            const Text(
                              'Rekening toko belum diatur. Hubungi toko lewat '
                              'WhatsApp untuk informasi rekening.',
                            ),
                          const Divider(),
                          Row(
                            children: [
                              const Text('Jumlah transfer'),
                              const Spacer(),
                              Text(
                                formatRupiah(p.total),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: warnaGelap,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (p.statusBayar == 'Menunggu Verifikasi')
                      const Text(
                        'Bukti transfer sudah terkirim. Admin akan memeriksanya.',
                      ),
                    if (p.statusBayar == 'Terverifikasi')
                      const Text(
                        'Pembayaranmu sudah diverifikasi. Terima kasih!',
                        style: TextStyle(
                          color: warnaUtama,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    if (p.statusBayar == 'Ditolak')
                      const Text(
                        'Bukti sebelumnya ditolak. Unggah bukti yang jelas atau '
                        'hubungi toko.',
                        style: TextStyle(color: Color(0xFFB3261E)),
                      ),
                    if (bisaUnggah) ...[
                      const SizedBox(height: 8),
                      const Text(
                        'Unggah bukti transfer',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      if (_bukti != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.memory(_bukti!, height: 240),
                        ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: _mengirim ? null : _pilihFoto,
                        icon: const Icon(Icons.image_outlined),
                        label: Text(
                          _bukti == null ? 'Pilih foto bukti' : 'Ganti foto',
                        ),
                      ),
                      if (_error != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            _error!,
                            style: const TextStyle(color: Color(0xFFB3261E)),
                          ),
                        ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _mengirim ? null : () => _kirim(p),
                        child:
                            _mengirim
                                ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                                : const Text('Kirim Bukti Pembayaran'),
                      ),
                    ],
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () => hubungiTokoViaWa(context, p),
                      icon: const Icon(Icons.chat_outlined),
                      label: const Text('Hubungi toko via WhatsApp'),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
