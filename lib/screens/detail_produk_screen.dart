import 'package:flutter/material.dart';

import '../models/keranjang_item.dart';
import '../models/produk.dart';
import '../providers/keranjang_provider.dart';
import '../utils/app_theme.dart';
import '../widgets/gambar_produk.dart';
import 'keranjang_screen.dart';
import '../widgets/halaman_scaffold.dart';

/// Detail produk: foto, nama, kategori, harga, deskripsi, pilihan warna,
/// pilihan bentuk (bila ada), dan tombol tambah ke keranjang.
class DetailProdukScreen extends StatefulWidget {
  const DetailProdukScreen({super.key, required this.produk});

  final Produk produk;

  @override
  State<DetailProdukScreen> createState() => _DetailProdukScreenState();
}

class _DetailProdukScreenState extends State<DetailProdukScreen> {
  late String _warna;
  String? _bentuk;
  int _jumlah = 1;

  @override
  void initState() {
    super.initState();
    final p = widget.produk;
    _warna = p.warna.isNotEmpty ? p.warna.first : '-';
    _bentuk = p.bentuk.isNotEmpty ? p.bentuk.first : null;
  }

  void _tambahKeKeranjang() {
    keranjang.tambah(
      KeranjangItem(
        produk: widget.produk,
        warna: _warna,
        bentuk: _bentuk,
        jumlah: _jumlah,
      ),
    );
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: const Text('Produk ditambahkan ke keranjang'),
        action: SnackBarAction(
          label: 'LIHAT',
          onPressed: () {
            navigator.push(
              MaterialPageRoute<void>(builder: (_) => const KeranjangScreen()),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.produk;
    return HalamanScaffold(
      appBar: AppBar(title: const Text('Detail Produk')),
      body: ListView(
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: AspectRatio(
                aspectRatio: 1,
                child: GambarProduk(sumber: p.gambar),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Chip(
                  label: Text(p.kategori),
                  backgroundColor: warnaMint,
                  side: BorderSide.none,
                ),
                const SizedBox(height: 8),
                Text(
                  p.nama,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: warnaGelap,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  p.labelHarga,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: warnaUtama,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Deskripsi',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(p.deskripsi),
                const SizedBox(height: 16),
                const Text(
                  'Pilihan warna',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final w in p.warna)
                      ChoiceChip(
                        label: Text(w),
                        selected: _warna == w,
                        onSelected: (_) => setState(() => _warna = w),
                      ),
                  ],
                ),
                if (p.bentuk.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'Pilihan bentuk',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final b in p.bentuk)
                        ChoiceChip(
                          label: Text(b),
                          selected: _bentuk == b,
                          onSelected: (_) => setState(() => _bentuk = b),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Text(
                      'Jumlah',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: _jumlah > 1
                          ? () => setState(() => _jumlah--)
                          : null,
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Text('$_jumlah', style: const TextStyle(fontSize: 16)),
                    IconButton(
                      onPressed: () => setState(() => _jumlah++),
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: _tambahKeKeranjang,
            icon: const Icon(Icons.add_shopping_cart),
            label: const Text('Tambah ke Keranjang'),
          ),
        ),
      ),
    );
  }
}
