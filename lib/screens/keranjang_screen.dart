import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/keranjang_item.dart';
import '../providers/keranjang_provider.dart';
import '../utils/app_theme.dart';
import '../utils/format.dart';
import '../widgets/gambar_produk.dart';
import 'checkout_screen.dart';
import '../widgets/halaman_scaffold.dart';

/// Isi keranjang: ubah jumlah, hapus, lalu lanjut ke checkout.
class KeranjangScreen extends StatelessWidget {
  const KeranjangScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return HalamanScaffold(
      appBar: AppBar(title: const Text('Keranjang')),
      body: Consumer<KeranjangProvider>(
        builder: (context, keranjang, _) {
          if (keranjang.kosong) {
            return const Center(child: Text('Keranjang masih kosong'));
          }
          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: keranjang.items.length,
                  separatorBuilder: (context, i) => const SizedBox(height: 12),
                  itemBuilder:
                      (context, i) => _BarisKeranjang(item: keranjang.items[i]),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          const Text('Total'),
                          const Spacer(),
                          Text(
                            formatRupiah(keranjang.total),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: warnaGelap,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => const CheckoutScreen(),
                            ),
                          );
                        },
                        child: const Text('Checkout'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _BarisKeranjang extends StatelessWidget {
  const _BarisKeranjang({required this.item});

  final KeranjangItem item;

  @override
  Widget build(BuildContext context) {
    final keranjang = context.read<KeranjangProvider>();
    final detail = [
      item.warna,
      if (item.bentuk != null) item.bentuk!,
    ].join(' • ');
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: GambarProduk(
              sumber: item.produk.gambar,
              lebar: 64,
              tinggi: 64,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.produk.nama,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(detail, style: const TextStyle(fontSize: 12)),
                Text(
                  formatRupiah(item.subtotal),
                  style: const TextStyle(
                    color: warnaUtama,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed:
                        () => keranjang.ubahJumlah(item, item.jumlah - 1),
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text('${item.jumlah}'),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed:
                        () => keranjang.ubahJumlah(item, item.jumlah + 1),
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
              TextButton(
                onPressed: () => keranjang.hapus(item),
                child: const Text('Hapus'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
