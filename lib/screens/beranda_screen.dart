import 'package:flutter/material.dart';

import '../models/produk.dart';
import '../providers/keranjang_provider.dart';
import '../services/auth_service.dart';
import '../services/produk_service.dart';
import '../utils/app_theme.dart';
import '../widgets/gambar_produk.dart';
import '../widgets/halaman_scaffold.dart';
import 'detail_produk_screen.dart';
import 'keranjang_screen.dart';
import 'qr_profil_screen.dart';
import 'riwayat_screen.dart';

/// Beranda pembeli: katalog produk AmeKey (Standar dan Custom) dari Firestore.
class BerandaScreen extends StatefulWidget {
  const BerandaScreen({super.key});

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  late final Stream<List<Produk>> _produk;
  String _filter = 'Semua';

  @override
  void initState() {
    super.initState();
    _produk = ProdukService.pantauSemua();
  }

  void _buka(Widget halaman) {
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => halaman));
  }

  Future<void> _konfirmasiKeluar() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Keluar dari akun?'),
            content: const Text(
              'Keranjang yang belum di-checkout akan dikosongkan.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Keluar'),
              ),
            ],
          ),
    );
    if (yakin == true) await AuthService.keluar();
  }

  @override
  Widget build(BuildContext context) {
    return HalamanScaffold(
      lebarMaks: 1100,
      appBar: AppBar(
        title: const Text('AmeKey Store'),
        actions: [
          IconButton(
            tooltip: 'QR Profil',
            icon: const Icon(Icons.qr_code_2),
            onPressed: () => _buka(const QrProfilScreen()),
          ),
          IconButton(
            tooltip: 'Riwayat transaksi',
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: () => _buka(const RiwayatScreen()),
          ),
          ListenableBuilder(
            listenable: keranjang,
            builder:
                (context, _) => IconButton(
                  tooltip: 'Keranjang',
                  icon: Badge(
                    label: Text('${keranjang.jumlahItem}'),
                    isLabelVisible: keranjang.jumlahItem > 0,
                    child: const Icon(Icons.shopping_cart_outlined),
                  ),
                  onPressed: () => _buka(const KeranjangScreen()),
                ),
          ),
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: _konfirmasiKeluar,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Material(
              color: warnaMint,
              borderRadius: BorderRadius.circular(14),
              child: ListTile(
                leading: const Icon(Icons.qr_code_2, color: warnaGelap),
                title: const Text(
                  'QR Profil AmeKey',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: warnaGelap,
                  ),
                ),
                subtitle: const Text('Bantu penemu mengembalikan barangmu'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _buka(const QrProfilScreen()),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Row(
              children: [
                for (final nama in const ['Semua', 'Standar', 'Custom'])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(nama),
                      selected: _filter == nama,
                      onSelected: (_) => setState(() => _filter = nama),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Produk>>(
              stream: _produk,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Produk gagal dimuat. Periksa koneksi internet.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: warnaUtama),
                  );
                }
                final daftar =
                    snapshot.data!
                        .where(
                          (p) => _filter == 'Semua' || p.kategori == _filter,
                        )
                        .toList();
                if (daftar.isEmpty) {
                  return const Center(child: Text('Belum ada produk'));
                }
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.68,
                  ),
                  itemCount: daftar.length,
                  itemBuilder: (context, i) => _KartuProduk(produk: daftar[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _KartuProduk extends StatelessWidget {
  const _KartuProduk({required this.produk});

  final Produk produk;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => DetailProdukScreen(produk: produk),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SizedBox(
                width: double.infinity,
                child: GambarProduk(sumber: produk.gambar),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    produk.nama,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: warnaGelap,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    produk.labelHarga,
                    style: const TextStyle(
                      color: warnaUtama,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
