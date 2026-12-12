import 'dart:async';
import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../models/pesanan.dart';
import '../providers/keranjang_provider.dart';
import '../services/pesanan_service.dart';
import '../utils/app_theme.dart';
import '../utils/format.dart';
import '../utils/validator.dart';
import '../utils/whatsapp.dart';
import '../widgets/halaman_scaffold.dart';
import 'pembayaran_screen.dart';
import 'riwayat_screen.dart';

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

  late final DocumentReferencePesanan _ref;
  late final String _nomor;

  DateTime? _jadwal;
  LatLng? _lokasiTerpilih;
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

  Future<void> _pilihLokasi() async {
    FocusScope.of(context).unfocus();

    final hasil = await Navigator.push<_HasilLokasi>(
      context,
      MaterialPageRoute<_HasilLokasi>(
        builder: (_) => PilihLokasiScreen(lokasiAwal: _lokasiTerpilih),
      ),
    );

    if (hasil == null || !mounted) return;

    setState(() {
      _lokasiTerpilih = hasil.lokasi;
      _alamat.text = hasil.alamat;
    });
  }

  String _alamatUntukPesanan() {
    final alamat = _alamat.text.trim();

    if (_lokasiTerpilih == null) {
      return alamat;
    }

    return '$alamat\n'
        'Koordinat lokasi: '
        '${_lokasiTerpilih!.latitude.toStringAsFixed(6)}, '
        '${_lokasiTerpilih!.longitude.toStringAsFixed(6)}';
  }

  Future<void> _kirim() async {
    FocusScope.of(context).unfocus();

    if (!_form.currentState!.validate()) return;

    final keranjang = context.read<KeranjangProvider>();
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      setState(() {
        _error = 'Sesi login berakhir. Silakan masuk lagi.';
      });
      return;
    }

    if (keranjang.kosong) {
      setState(() {
        _error = 'Keranjang kosong.';
      });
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
      alamat: _alamatUntukPesanan(),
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
                    hintText: 'Alamat otomatis dari peta atau isi manual',
                  ),
                  validator: validasiAlamat,
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _pilihLokasi,
                  icon: const Icon(Icons.location_on_outlined),
                  label: Text(
                    _lokasiTerpilih == null
                        ? 'Pilih Lokasi di Peta'
                        : 'Ubah Lokasi di Peta',
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                ),
                if (_lokasiTerpilih != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: warnaMint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.location_on, color: warnaUtama),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Lokasi berhasil dipilih\n'
                            '${_lokasiTerpilih!.latitude.toStringAsFixed(6)}, '
                            '${_lokasiTerpilih!.longitude.toStringAsFixed(6)}',
                          ),
                        ),
                        IconButton(
                          tooltip: 'Hapus lokasi',
                          onPressed: () {
                            setState(() {
                              _lokasiTerpilih = null;
                            });
                          },
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                  ),
                ],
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

/// Data hasil pemilihan lokasi.
class _HasilLokasi {
  const _HasilLokasi({required this.lokasi, required this.alamat});

  final LatLng lokasi;
  final String alamat;
}

/// Halaman peta dan pengambilan GPS pembeli.
class PilihLokasiScreen extends StatefulWidget {
  const PilihLokasiScreen({super.key, this.lokasiAwal});

  final LatLng? lokasiAwal;

  @override
  State<PilihLokasiScreen> createState() => _PilihLokasiScreenState();
}

class _PilihLokasiScreenState extends State<PilihLokasiScreen> {
  static const LatLng _lokasiDefault = LatLng(-1.6101, 103.6131);

  final MapController _mapController = MapController();

  // Geocoding versi 5.x menggunakan objek Geocoding.
  final Geocoding _geocoding = Geocoding();

  late LatLng _lokasiPeta;

  bool _petaSiap = false;
  bool _mengambilGps = true;
  bool _mengubahAlamat = false;

  String? _pesanLokasi;

  @override
  void initState() {
    super.initState();

    _lokasiPeta = widget.lokasiAwal ?? _lokasiDefault;

    if (widget.lokasiAwal == null) {
      _ambilLokasiGps();
    } else {
      _mengambilGps = false;
    }
  }

  Future<void> _ambilLokasiGps() async {
    try {
      final aktif = await Geolocator.isLocationServiceEnabled();

      if (!aktif) {
        throw Exception(
          'GPS belum aktif. Aktifkan lokasi pada HP terlebih dahulu.',
        );
      }

      LocationPermission izin = await Geolocator.checkPermission();

      if (izin == LocationPermission.denied) {
        izin = await Geolocator.requestPermission();
      }

      if (izin == LocationPermission.denied) {
        throw Exception('Izin lokasi belum diberikan.');
      }

      if (izin == LocationPermission.deniedForever) {
        throw Exception(
          'Izin lokasi ditolak permanen. Aktifkan melalui pengaturan aplikasi.',
        );
      }

      final posisi = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );

      if (!mounted) return;

      final lokasi = LatLng(posisi.latitude, posisi.longitude);

      setState(() {
        _lokasiPeta = lokasi;
        _pesanLokasi = null;
        _mengambilGps = false;
      });

      if (_petaSiap) {
        _mapController.move(lokasi, 17);
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _mengambilGps = false;
        _pesanLokasi = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _gunakanLokasi() async {
    setState(() {
      _mengubahAlamat = true;
    });

    try {
      final daftar = await _geocoding.placemarkFromCoordinates(
        _lokasiPeta.latitude,
        _lokasiPeta.longitude,
      );

      String alamat = '';

      if (daftar.isNotEmpty) {
        final tempat = daftar.first;

        final bagian = <String?>[
          tempat.street,
          tempat.subLocality,
          tempat.locality,
          tempat.subAdministrativeArea,
          tempat.administrativeArea,
          tempat.postalCode,
          tempat.country,
        ];

        final unik = <String>[];

        for (final item in bagian) {
          final teks = item?.trim() ?? '';

          if (teks.isNotEmpty && !unik.contains(teks)) {
            unik.add(teks);
          }
        }

        alamat = unik.join(', ');
      }

      if (alamat.isEmpty) {
        alamat = 'Lokasi pilihan pembeli';
      }

      if (!mounted) return;

      Navigator.pop(context, _HasilLokasi(lokasi: _lokasiPeta, alamat: alamat));
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _mengubahAlamat = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Alamat otomatis gagal didapatkan. '
            'Coba pilih titik lain atau isi alamat secara manual.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih Lokasi Pengiriman'),
        actions: [
          IconButton(
            tooltip: 'Ambil lokasi GPS lagi',
            onPressed: _mengambilGps ? null : _ambilLokasiGps,
            icon: const Icon(Icons.my_location),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: warnaUtama),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Geser peta sampai pin berada tepat di lokasi rumah '
                    'atau tujuan pengiriman.',
                  ),
                ),
              ],
            ),
          ),
          if (_mengambilGps) const LinearProgressIndicator(),
          if (_pesanLokasi != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              color: Colors.orange.withValues(alpha: 0.12),
              child: Text(
                'GPS: $_pesanLokasi\n'
                'Kamu masih bisa menggeser peta secara manual.',
                style: const TextStyle(fontSize: 12),
              ),
            ),
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _lokasiPeta,
                    initialZoom: 15,
                    onMapReady: () {
                      _petaSiap = true;

                      if (widget.lokasiAwal == null &&
                          _lokasiPeta != _lokasiDefault) {
                        _mapController.move(_lokasiPeta, 17);
                      }
                    },
                    onPositionChanged: (camera, hasGesture) {
                      if (hasGesture) {
                        setState(() {
                          _lokasiPeta = camera.center;
                        });
                      }
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'id.ac.uinjambi.si5c.amekeystore',
                    ),
                  ],
                ),
                const IgnorePointer(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 36),
                    child: Icon(Icons.location_on, color: Colors.red, size: 48),
                  ),
                ),
                Positioned(
                  left: 8,
                  bottom: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      '© OpenStreetMap contributors',
                      style: TextStyle(fontSize: 10),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 8,
                  offset: Offset(0, -2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Koordinat lokasi terpilih',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 5),
                Text(
                  '${_lokasiPeta.latitude.toStringAsFixed(6)}, '
                  '${_lokasiPeta.longitude.toStringAsFixed(6)}',
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed:
                      _mengambilGps || _mengubahAlamat ? null : _gunakanLokasi,
                  icon:
                      _mengubahAlamat
                          ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                          : const Icon(Icons.check),
                  label: Text(
                    _mengubahAlamat
                        ? 'Mengambil alamat...'
                        : 'Gunakan Lokasi Ini',
                  ),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
