import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/produk.dart';
import '../providers/keranjang_provider.dart';
import '../services/auth_service.dart';
import '../services/produk_service.dart';
import '../utils/app_theme.dart';
import '../utils/format.dart';
import '../widgets/gambar_produk.dart';
import '../widgets/halaman_scaffold.dart';
import 'detail_produk_screen.dart';
import 'keranjang_screen.dart';
import 'qr_profil_screen.dart';
import 'riwayat_screen.dart';

/// Beranda pembeli: katalog produk AmeKey.
class BerandaScreen extends StatefulWidget {
  const BerandaScreen({super.key});

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  late final Stream<List<Produk>> _produk;
  final _cari = TextEditingController();
  String _filter = 'Semua';
  String _kata = '';

  @override
  void initState() {
    super.initState();
    _produk = ProdukService.pantauSemua();
  }

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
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
              'Keranjang belanjamu akan tetap tersimpan '
              'dan bisa dibuka kembali saat login.',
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

    if (yakin == true) {
      await AuthService.keluar();
    }
  }

  List<Produk> _saring(List<Produk> semua) {
    final kata = _kata.trim().toLowerCase();

    return semua.where((p) {
      final cocokKategori = _filter == 'Semua' || p.kategori == _filter;

      final cocokKata =
          kata.isEmpty ||
          p.nama.toLowerCase().contains(kata) ||
          p.deskripsi.toLowerCase().contains(kata);

      return cocokKategori && cocokKata;
    }).toList();
  }

  Widget _kepala() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Temukan AmeKey untuk barang kesayanganmu.',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Color(0xFF5B7F7E),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _cari,
            textInputAction: TextInputAction.search,
            onChanged: (nilai) => setState(() => _kata = nilai),
            decoration: InputDecoration(
              hintText: 'Cari produk AmeKey...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon:
                  _kata.isEmpty
                      ? null
                      : IconButton(
                        tooltip: 'Hapus pencarian',
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _cari.clear();
                          setState(() => _kata = '');
                        },
                      ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (final nama in const ['Semua', 'Standar', 'Custom'])
                ChoiceChip(
                  label: Text(nama),
                  selected: _filter == nama,
                  onSelected: (_) {
                    setState(() => _filter = nama);
                  },
                ),
            ],
          ),
          const SizedBox(height: 12),
          Material(
            color: warnaMint,
            borderRadius: BorderRadius.circular(14),
            child: ListTile(
              dense: true,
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
          const SizedBox(height: 20),
          const Text(
            'Pilihan Produk',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: warnaGelap,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Pilih AmeKey sesuai gayamu.',
            style: TextStyle(color: Color(0xFF5B7F7E)),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _pesan(Widget isi) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Padding(padding: const EdgeInsets.all(24), child: isi),
      ),
    );
  }

  Widget _logoAppBar() {
    return Container(
      width: 52,
      height: 52,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: Image.asset('assets/images/logo.png', fit: BoxFit.contain),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return HalamanScaffold(
      lebarMaks: 1100,
      appBar: AppBar(
        toolbarHeight: 68,
        titleSpacing: 12,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _logoAppBar(),
            const SizedBox(width: 10),
            const Flexible(
              child: Text(
                'AmeKey Store',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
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
          Consumer<KeranjangProvider>(
            builder:
                (context, keranjang, _) => IconButton(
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
      body: StreamBuilder<List<Produk>>(
        stream: _produk,
        builder: (context, snapshot) {
          final slivers = <Widget>[SliverToBoxAdapter(child: _kepala())];

          if (snapshot.hasError) {
            slivers.add(
              _pesan(
                const Text(
                  'Produk gagal dimuat. Periksa koneksi internet.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          } else if (!snapshot.hasData) {
            slivers.add(
              _pesan(const CircularProgressIndicator(color: warnaUtama)),
            );
          } else {
            final daftar = _saring(snapshot.data!);

            if (daftar.isEmpty) {
              slivers.add(
                _pesan(
                  Text(
                    _kata.isEmpty
                        ? 'Belum ada produk'
                        : 'Produk "$_kata" tidak ditemukan',
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            } else {
              slivers.add(
                SliverLayoutBuilder(
                  builder: (context, constraints) {
                    const jarak = 14.0;
                    final lebarArea = constraints.crossAxisExtent - 32;
                    final kolom = (lebarArea / (240 + jarak)).ceil();
                    final lebarItem = (lebarArea - (kolom - 1) * jarak) / kolom;

                    return SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      sliver: SliverGrid.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: kolom,
                          mainAxisSpacing: jarak,
                          crossAxisSpacing: jarak,
                          mainAxisExtent: lebarItem + 130,
                        ),
                        itemCount: daftar.length,
                        itemBuilder: (context, i) {
                          return _KartuProduk(produk: daftar[i]);
                        },
                      ),
                    );
                  },
                ),
              );
            }
          }

          return CustomScrollView(slivers: slivers);
        },
      ),
      bottomNavigationBar: Consumer<KeranjangProvider>(
        builder: (context, keranjang, _) {
          if (keranjang.kosong) {
            return const SizedBox.shrink();
          }

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: FilledButton.icon(
                onPressed: () {
                  _buka(const KeranjangScreen());
                },
                icon: const Icon(Icons.shopping_cart_outlined),
                label: Text(
                  'Lihat Keranjang • ${keranjang.jumlahItem} item • '
                  '${formatRupiah(keranjang.total)}',
                ),
              ),
            ),
          );
        },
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
      elevation: 1,
      shadowColor: const Color(0x33000000),
      borderRadius: BorderRadius.circular(18),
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
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Container(
                color: warnaMint,
                child: GambarProduk(sumber: produk.gambar, fit: BoxFit.contain),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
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
                  const SizedBox(height: 4),
                  Text(
                    produk.deskripsi,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF5B7F7E),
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
