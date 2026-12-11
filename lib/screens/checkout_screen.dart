import 'dart:async';
import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/pesanan.dart';
import '../providers/keranjang_provider.dart';
import '../services/pesanan_service.dart';
import '../utils/app_theme.dart';
import '../utils/format.dart';
import '../utils/validator.dart';
import '../utils/whatsapp.dart';
import 'pembayaran_screen.dart';
import 'riwayat_screen.dart';
import '../widgets/halaman_scaffold.dart';

/// Checkout: data penerima, catatan custom, jadwal, ringkasan, lalu simpan
/// pesanan ke Cloud Firestore.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _hp = TextEditingController();
  final _alamat = TextEditingController();
  final _catatan = TextEditingController();
  final _jadwalTeks = TextEditingController();

  // Dokumen dan nomor dibuat sekali, sehingga mencoba ulang tidak menggandakan pesanan.
  late final DocumentReferencePesanan _ref;
  late final String _nomor;

  DateTime? _jadwal;
  bool _menyimpan = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _ref = PesananService.dokumenBaru();
    final sekarang = DateTime.now();
    final acak = 1000 + Random().nextInt(9000);
    _nomor = 'AK-${kodeTanggal(sekarang)}-$acak';
    _nama.text = FirebaseAuth.instance.currentUser?.displayName ?? '';
  }

  @override
  void dispose() {
    _nama.dispose();
    _hp.dispose();
    _alamat.dispose();
    _catatan.dispose();
    _jadwalTeks.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final sekarang = DateTime.now();
    final hasil = await showDatePicker(
      context: context,
      initialDate: _jadwal ?? sekarang,
      firstDate: sekarang,
      lastDate: sekarang.add(const Duration(days: 365)),
    );
    if (hasil == null) return;
    setState(() {
      _jadwal = hasil;
      _jadwalTeks.text = formatTanggal(hasil);
    });
  }

  Future<void> _kirim() async {
    // Menutup keyboard sebelum memproses.
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    final keranjang = context.read<KeranjangProvider>();

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() => _error = 'Sesi login berakhir. Silakan masuk lagi.');
      return;
    }
    if (keranjang.kosong) {
      setState(() => _error = 'Keranjang kosong.');
      return;
    }

    setState(() {
      _menyimpan = true;
      _error = null;
    });

    final pesanan = Pesanan(
      id: _ref.id,
      nomorPesanan: _nomor,
      userId: user.uid,
      emailPembeli: user.email ?? '',
      tanggal: DateTime.now(),
      items: keranjang.items.map(ItemPesanan.dariKeranjang).toList(),
      total: keranjang.total,
      namaPenerima: _nama.text.trim(),
      noHp: _hp.text.trim(),
      alamat: _alamat.text.trim(),
      catatanCustom: _catatan.text.trim(),
      jadwal: _jadwal,
      status: 'Menunggu',
      metodeBayar: 'Transfer Manual',
      statusBayar: 'Belum Bayar',
    );

    try {
      await PesananService.simpan(
        _ref,
        pesanan,
      ).timeout(const Duration(seconds: 20));
    } on TimeoutException {
      if (mounted) {
        setState(() {
          _menyimpan = false;
          _error = 'Koneksi lambat. Periksa internet lalu tekan Kirim lagi.';
        });
      }
      return;
    } catch (_) {
      if (mounted) {
        setState(() {
          _menyimpan = false;
          _error = 'Pesanan belum tersimpan. Coba lagi.';
        });
      }
      return;
    }

    if (!mounted) return;
    final navigator = Navigator.of(context);
    keranjang.kosongkan();
    final bayarSekarang = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            icon: const Icon(Icons.check_circle, color: warnaUtama, size: 48),
            title: const Text('Pesanan berhasil disimpan'),
            content: Text(
              'Nomor pesanan: $_nomor\nStatus: Menunggu\n\n'
              'Beritahu toko lewat WhatsApp agar pesananmu cepat diproses, '
              'lalu lanjutkan dengan transfer manual dan unggah bukti.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Nanti'),
              ),
              OutlinedButton.icon(
                onPressed: () => hubungiTokoViaWa(context, pesanan),
                icon: const Icon(Icons.chat_outlined),
                label: const Text('Kirim via WhatsApp'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(120, 44)),
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Bayar sekarang'),
              ),
            ],
          ),
    );
    navigator.popUntil((rute) => rute.isFirst);
    navigator.push(
      MaterialPageRoute<void>(
        builder:
            (_) =>
                bayarSekarang == true
                    ? PembayaranScreen(pesananId: pesanan.id)
                    : const RiwayatScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final keranjang = context.watch<KeranjangProvider>();
    return HalamanScaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Ringkasan pesanan',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: warnaMint,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      for (final item in keranjang.items)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  '${item.jumlah}x ${item.produk.nama} '
                                  '(${item.warna}'
                                  '${item.bentuk == null ? '' : ', ${item.bentuk}'})',
                                ),
                              ),
                              Text(formatRupiah(item.subtotal)),
                            ],
                          ),
                        ),
                      const Divider(),
                      Row(
                        children: [
                          const Text(
                            'Total pembayaran',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const Spacer(),
                          Text(
                            formatRupiah(keranjang.total),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: warnaGelap,
                            ),
                          ),
                        ],
                      ),
                      if (keranjang.adaCustom)
                        const Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Text(
                            'Harga produk Custom adalah harga mulai dari.',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Data penerima',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nama,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Nama penerima'),
                  validator: validasiNama,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _hp,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Nomor HP/WhatsApp',
                    hintText: '081234567890',
                  ),
                  validator: validasiNoHp,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _alamat,
                  keyboardType: TextInputType.multiline,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Alamat pengiriman',
                  ),
                  validator: validasiAlamat,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _catatan,
                  keyboardType: TextInputType.multiline,
                  minLines: 2,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: 'Catatan custom / permintaan khusus (opsional)',
                    hintText:
                        keranjang.adaCustom
                            ? 'Nama atau inisial, gambar, atau pesan yang diinginkan'
                            : null,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _jadwalTeks,
                  readOnly: true,
                  onTap: _pilihTanggal,
                  decoration: const InputDecoration(
                    labelText: 'Tanggal yang diinginkan (opsional)',
                    suffixIcon: Icon(Icons.calendar_today_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Pembayaran: transfer manual. Setelah memesan, kamu akan '
                  'diarahkan untuk transfer dan mengunggah bukti.',
                  style: TextStyle(fontSize: 12),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: const TextStyle(color: Color(0xFFB3261E)),
                  ),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _menyimpan ? null : _kirim,
                  child:
                      _menyimpan
                          ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                          : const Text('Kirim Pesanan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
