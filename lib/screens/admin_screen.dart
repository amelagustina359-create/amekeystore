import 'dart:async';

import 'package:flutter/material.dart';

import '../models/pesanan.dart';
import '../models/produk.dart';
import '../services/auth_service.dart';
import '../services/pesanan_service.dart';
import '../services/produk_service.dart';
import '../utils/app_theme.dart';
import '../widgets/gambar_produk.dart';
import '../widgets/halaman_scaffold.dart';
import '../widgets/pesanan_card.dart';
import '../widgets/tab_qr_admin.dart';
import 'pengaturan_toko_screen.dart';
import 'produk_form_screen.dart';

/// Halaman admin: pesanan, produk, QR pembeli, dan pengaturan toko.
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  StreamSubscription<List<Pesanan>>? _langganan;
  final Map<String, String> _bayarSebelumnya = {};
  bool _pertama = true;
  int _perluTindakan = 0;

  @override
  void initState() {
    super.initState();
    _langganan = PesananService.semua().listen(
      _olahData,
      onError: (Object _) {},
    );
  }

  @override
  void dispose() {
    _langganan?.cancel();
    super.dispose();
  }

  void _olahData(List<Pesanan> daftar) {
    final baru = <Pesanan>[];
    final bukti = <Pesanan>[];

    if (!_pertama) {
      for (final p in daftar) {
        final lama = _bayarSebelumnya[p.id];

        if (lama == null) {
          baru.add(p);
        } else if (lama != 'Menunggu Verifikasi' &&
            p.statusBayar == 'Menunggu Verifikasi') {
          bukti.add(p);
        }
      }
    }

    _bayarSebelumnya
      ..clear()
      ..addEntries(daftar.map((p) => MapEntry(p.id, p.statusBayar)));

    _pertama = false;

    if (!mounted) return;

    setState(() {
      _perluTindakan =
          daftar
              .where(
                (p) =>
                    p.status == 'Menunggu' ||
                    p.statusBayar == 'Menunggu Verifikasi',
              )
              .length;
    });

    final pesan = <String>[];

    if (baru.length == 1) {
      pesan.add(
        'Pesanan baru ${baru.first.nomorPesanan} '
        'dari ${baru.first.namaPenerima}',
      );
    } else if (baru.length > 1) {
      pesan.add('${baru.length} pesanan baru masuk');
    }

    if (bukti.length == 1) {
      pesan.add('Bukti transfer baru untuk ${bukti.first.nomorPesanan}');
    } else if (bukti.length > 1) {
      pesan.add('${bukti.length} bukti transfer baru');
    }

    if (pesan.isEmpty) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(pesan.join('\n')),
        duration: const Duration(seconds: 8),
      ),
    );
  }

  /// Menampilkan informasi pesanan yang perlu ditindaklanjuti.
  void _bukaNotifikasi() {
    showDialog<void>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.notifications_active_outlined),
                SizedBox(width: 8),
                Flexible(child: Text('Notifikasi Pesanan')),
              ],
            ),
            content: Text(
              _perluTindakan > 0
                  ? 'Ada $_perluTindakan pesanan yang perlu diperiksa. '
                      'Silakan buka tab Pesanan.'
                  : 'Tidak ada pesanan yang perlu diperiksa.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  DefaultTabController.of(context).animateTo(0);
                },
                child: const Text('Lihat Pesanan'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Tutup'),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: HalamanScaffold(
        lebarMaks: 900,
        appBar: AppBar(
          title: const Text('Admin AmeKey'),
          actions: [
            // Ikon lonceng notifikasi pesanan.
            IconButton(
              tooltip: 'Notifikasi pesanan',
              onPressed: _bukaNotifikasi,
              icon: Badge(
                isLabelVisible: _perluTindakan > 0,
                label: Text('$_perluTindakan'),
                child: const Icon(Icons.notifications_outlined),
              ),
            ),

            IconButton(
              tooltip: 'Pengaturan toko',
              icon: const Icon(Icons.storefront_outlined),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const PengaturanTokoScreen(),
                  ),
                );
              },
            ),
            IconButton(
              tooltip: 'Keluar',
              icon: const Icon(Icons.logout),
              onPressed: AuthService.keluar,
            ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Pesanan'),
                    if (_perluTindakan > 0) ...[
                      const SizedBox(width: 6),
                      Badge(label: Text('$_perluTindakan')),
                    ],
                  ],
                ),
              ),
              const Tab(text: 'Produk'),
              const Tab(text: 'QR'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [_TabPesanan(), _TabProduk(), TabQrAdmin()],
        ),
      ),
    );
  }
}

class _TabPesanan extends StatelessWidget {
  const _TabPesanan();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Pesanan>>(
      stream: PesananService.semua(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Data gagal dimuat.'));
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: warnaUtama),
          );
        }

        final daftar = snapshot.data!;

        if (daftar.isEmpty) {
          return const Center(child: Text('Belum ada pesanan masuk'));
        }

        final menunggu =
            daftar.where((e) => e.statusBayar == 'Menunggu Verifikasi').length;

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: daftar.length + 1,
          itemBuilder: (context, i) {
            if (i == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  'Total pesanan: ${daftar.length} • '
                  'Menunggu verifikasi: $menunggu',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              );
            }

            return PesananCard(pesanan: daftar[i - 1], admin: true);
          },
        );
      },
    );
  }
}

class _TabProduk extends StatelessWidget {
  const _TabProduk();

  Future<void> _buka(BuildContext context, [Produk? produk]) async {
    final messenger = ScaffoldMessenger.of(context);

    final hasil = await Navigator.push<String>(
      context,
      MaterialPageRoute<String>(
        builder: (_) => ProdukFormScreen(produk: produk),
      ),
    );

    if (hasil != null) {
      messenger.showSnackBar(SnackBar(content: Text(hasil)));
    }
  }

  Future<void> _hapus(BuildContext context, Produk produk) async {
    final messenger = ScaffoldMessenger.of(context);

    final yakin = await showDialog<bool>(
      context: context,
      builder:
          (dialog) => AlertDialog(
            title: const Text('Hapus produk?'),
            content: Text('"${produk.nama}" akan dihapus dari katalog.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialog, false),
                child: const Text('Batal'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialog, true),
                child: const Text('Hapus'),
              ),
            ],
          ),
    );

    if (yakin != true) return;

    try {
      await ProdukService.hapus(produk.id);
      messenger.showSnackBar(const SnackBar(content: Text('Produk dihapus')));
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Produk gagal dihapus. Coba lagi.')),
      );
    }
  }

  Future<void> _impor(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);

    final yakin = await showDialog<bool>(
      context: context,
      builder:
          (dialog) => AlertDialog(
            title: const Text('Impor katalog awal?'),
            content: const Text(
              'Produk katalog awal (Tahap 1) disalin ke Firestore. '
              'Produk dengan ID yang sama akan ditimpa.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialog, false),
                child: const Text('Batal'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialog, true),
                child: const Text('Impor'),
              ),
            ],
          ),
    );

    if (yakin != true) return;

    try {
      final jumlah = await ProdukService.imporDariKatalogGithub();
      messenger.showSnackBar(SnackBar(content: Text('$jumlah produk diimpor')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Impor gagal: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Produk>>(
      stream: ProdukService.pantauSemua(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Produk gagal dimuat.'));
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: warnaUtama),
          );
        }

        final daftar = snapshot.data!;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(160, 48),
                  ),
                  onPressed: () => _buka(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Tambah Produk'),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(160, 48),
                  ),
                  onPressed: () => _impor(context),
                  icon: const Icon(Icons.download_outlined),
                  label: const Text('Impor katalog awal'),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (daftar.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Belum ada produk. Tambah produk atau impor katalog awal.',
                  textAlign: TextAlign.center,
                ),
              ),

            for (final produk in daftar)
              Card(
                color: Colors.white,
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: GambarProduk(
                      sumber: produk.gambar,
                      lebar: 52,
                      tinggi: 52,
                    ),
                  ),
                  title: Text(
                    produk.nama,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text('${produk.kategori} • ${produk.labelHarga}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Ubah',
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => _buka(context, produk),
                      ),
                      IconButton(
                        tooltip: 'Hapus',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _hapus(context, produk),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
