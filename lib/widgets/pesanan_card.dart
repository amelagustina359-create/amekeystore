import 'package:flutter/material.dart';

import '../models/pesanan.dart';
import '../services/pesanan_service.dart';
import '../utils/app_theme.dart';
import '../screens/pembayaran_screen.dart';
import '../utils/format.dart';
import '../utils/whatsapp.dart';
import 'bukti_dialog.dart';
import 'qr_pesanan.dart';

/// Kartu satu transaksi. Bila [admin] true, tersedia menu ubah status.
class PesananCard extends StatelessWidget {
  const PesananCard({super.key, required this.pesanan, this.admin = false});

  final Pesanan pesanan;
  final bool admin;

  Future<void> _ubahStatus(BuildContext context, String status) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await PesananService.ubahStatus(pesanan.id, status);
      messenger.showSnackBar(
        SnackBar(content: Text('Status diubah menjadi $status')),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Status gagal diubah. Coba lagi.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = pesanan;
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        title: Text(
          p.nomorPesanan,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: warnaGelap,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(formatTanggalJam(p.tanggal)),
            Text(formatRupiah(p.total)),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                _LencanaStatus(status: p.status),
                _LencanaBayar(status: p.statusBayar),
              ],
            ),
          ],
        ),
        children: [
          const Text('Produk', style: TextStyle(fontWeight: FontWeight.bold)),
          for (final item in p.items)
            Text(
              '${item.jumlah}x ${item.nama} (${item.kategori}, ${item.warna}'
              '${item.bentuk.isEmpty ? '' : ', ${item.bentuk}'}) '
              '- ${formatRupiah(item.subtotal)}',
            ),
          const SizedBox(height: 8),
          const Text('Penerima', style: TextStyle(fontWeight: FontWeight.bold)),
          Text('${p.namaPenerima} • ${p.noHp}'),
          Text(p.alamat),
          if (admin && p.emailPembeli.isNotEmpty)
            Text('Akun pembeli: ${p.emailPembeli}'),
          if (p.catatanCustom.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Text(
              'Catatan custom',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(p.catatanCustom),
          ],
          if (p.jadwal != null) ...[
            const SizedBox(height: 8),
            Text('Tanggal diinginkan: ${formatTanggal(p.jadwal!)}'),
          ],
          const SizedBox(height: 8),
          Text('Pembayaran: ${p.metodeBayar} (${p.statusBayar})'),
          const SizedBox(height: 8),
          if (admin)
            QrAdminPesanan(pesanan: p)
          else
            QrPembeliPesanan(pesanan: p),
          const SizedBox(height: 12),
          if (!admin) ...[
            if ((p.statusBayar == 'Belum Bayar' ||
                    p.statusBayar == 'Ditolak') &&
                p.status != 'Dibatalkan')
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => PembayaranScreen(pesananId: p.id),
                      ),
                    );
                  },
                  icon: const Icon(Icons.payments_outlined),
                  label: const Text('Bayar / Unggah bukti'),
                ),
              ),
            OutlinedButton.icon(
              onPressed: () => hubungiTokoViaWa(context, p),
              icon: const Icon(Icons.chat_outlined),
              label: const Text('Hubungi toko via WhatsApp'),
            ),
          ],
          if (admin) ...[
            if (p.statusBayar != 'Belum Bayar')
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: FilledButton.icon(
                  onPressed: () => tampilkanBukti(context, p),
                  icon: const Icon(Icons.receipt_outlined),
                  label: const Text('Lihat bukti dan verifikasi'),
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OutlinedButton.icon(
                onPressed: () => hubungiPembeliViaWa(context, p),
                icon: const Icon(Icons.chat_outlined),
                label: const Text('Hubungi pembeli via WhatsApp'),
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (status) => _ubahStatus(context, status),
              itemBuilder:
                  (context) => [
                    for (final s in daftarStatus)
                      PopupMenuItem<String>(value: s, child: Text(s)),
                  ],
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: warnaUtama),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Ubah status: ${p.status}'),
                    const Icon(Icons.arrow_drop_down),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LencanaStatus extends StatelessWidget {
  const _LencanaStatus({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    late final Color latar;
    late final Color teks;
    switch (status) {
      case 'Diproses':
        latar = const Color(0xFFE3F2FD);
        teks = const Color(0xFF1565C0);
      case 'Dikirim':
        latar = const Color(0xFFEDE7F6);
        teks = const Color(0xFF5E35B1);
      case 'Selesai':
        latar = const Color(0xFFE8F5E9);
        teks = const Color(0xFF2E7D32);
      case 'Dibatalkan':
        latar = const Color(0xFFFDECEA);
        teks = const Color(0xFFB3261E);
      default:
        latar = const Color(0xFFFFF3E0);
        teks = const Color(0xFFE65100);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: latar,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(color: teks, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _LencanaBayar extends StatelessWidget {
  const _LencanaBayar({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final Color latar;
    final Color teks;
    switch (status) {
      case 'Menunggu Verifikasi':
        latar = const Color(0xFFE3F2FD);
        teks = const Color(0xFF1565C0);
      case 'Terverifikasi':
        latar = const Color(0xFFE8F5E9);
        teks = const Color(0xFF2E7D32);
      case 'Ditolak':
        latar = const Color(0xFFFDECEA);
        teks = const Color(0xFFB3261E);
      default:
        latar = const Color(0xFFF1F1F1);
        teks = const Color(0xFF555555);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: latar,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(color: teks, fontWeight: FontWeight.w600),
      ),
    );
  }
}
