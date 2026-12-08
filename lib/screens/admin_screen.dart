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
import 'pengaturan_toko_screen.dart';
import 'produk_form_screen.dart';

/// Halaman admin: pesanan (status dan verifikasi pembayaran), produk
/// (tambah, ubah, hapus), dan pengaturan toko. Hanya untuk peran `admin`.
class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: HalamanScaffold(
        lebarMaks: 900,
        appBar: AppBar(
          title: const Text('Admin AmeKey'),
          actions: [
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
          bottom: const TabBar(
            tabs: [Tab(text: 'Pesanan'), Tab(text: 'Produk')],
          ),
        ),
        body: const TabBarView(children: [_TabPesanan(), _TabProduk()]),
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
