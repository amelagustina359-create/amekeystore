import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../models/produk.dart';
import '../services/produk_service.dart';
import '../utils/app_theme.dart';
import '../utils/kompres_gambar.dart';
import '../utils/teks_daftar.dart';
import '../utils/validator.dart';
import '../widgets/gambar_produk.dart';
import '../widgets/halaman_scaffold.dart';

/// Form admin untuk menambah atau mengubah produk. Foto dapat diunggah dari
/// galeri (disimpan di Firestore) atau memakai alamat gambar.
class ProdukFormScreen extends StatefulWidget {
  const ProdukFormScreen({super.key, this.produk});

  /// Null berarti menambah produk baru.
  final Produk? produk;

  @override
  State<ProdukFormScreen> createState() => _ProdukFormScreenState();
}

class _ProdukFormScreenState extends State<ProdukFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _nama;
  late final TextEditingController _harga;
  late final TextEditingController _deskripsi;
  late final TextEditingController _warna;
  late final TextEditingController _bentuk;
  late final TextEditingController _url;

  late String _kategori;
  late bool _mulaiDari;
  String _fotoUnggahan = '';
  bool _menyimpan = false;
  String? _error;

  bool get _edit => widget.produk != null;

  @override
  void initState() {
    super.initState();
    final p = widget.produk;
    _nama = TextEditingController(text: p?.nama ?? '');
    _harga = TextEditingController(text: p == null ? '' : '${p.harga}');
    _deskripsi = TextEditingController(text: p?.deskripsi ?? '');
    _warna = TextEditingController(text: p?.warna.join(', ') ?? '');
    _bentuk = TextEditingController(text: p?.bentuk.join(', ') ?? '');
    final gambar = p?.gambar ?? '';
    _fotoUnggahan = gambar.startsWith('data:image') ? gambar : '';
    _url = TextEditingController(text: gambar.startsWith('http') ? gambar : '');
    _kategori = p?.kategori ?? 'Standar';
    _mulaiDari = p?.hargaMulaiDari ?? false;
  }

  @override
  void dispose() {
    _nama.dispose();
    _harga.dispose();
    _deskripsi.dispose();
    _warna.dispose();
    _bentuk.dispose();
    _url.dispose();
    super.dispose();
  }

  String get _gambarTerpilih =>
      _fotoUnggahan.isNotEmpty ? _fotoUnggahan : _url.text.trim();

  Future<void> _pilihFoto() async {
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (file == null) return;
      final bytes = kompresBukti(
        await file.readAsBytes(),
        lebarMaks: 600,
        kualitas: 75,
      );
      if (!mounted) return;
      setState(() {
        _fotoUnggahan = 'data:image/jpeg;base64,${base64Encode(bytes)}';
        _url.clear();
        _error = null;
      });
    } catch (_) {
      if (mounted) setState(() => _error = 'Foto gagal dibuka. Coba lagi.');
    }
  }

  Future<void> _simpan() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    final gambar = _gambarTerpilih;
    if (gambar.isEmpty) {
      setState(() => _error = 'Pilih foto produk atau isi alamat gambar.');
      return;
    }
    if (!gambar.startsWith('http') && !gambar.startsWith('data:image')) {
      setState(() => _error = 'Alamat gambar harus diawali https://');
      return;
    }
    if (gambar.length > 800000) {
      setState(() => _error = 'Foto terlalu besar. Pilih foto lain.');
      return;
    }

    setState(() {
      _menyimpan = true;
      _error = null;
    });
    final custom = _kategori == 'Custom';
    final produk = Produk(
      id: widget.produk?.id ?? ProdukService.idBaru(),
      nama: _nama.text.trim(),
      kategori: _kategori,
      harga: int.parse(_harga.text.trim()),
      hargaMulaiDari: _mulaiDari,
      deskripsi: _deskripsi.text.trim(),
      gambar: gambar,
      warna: pisahDaftar(_warna.text),
      bentuk: custom ? pisahDaftar(_bentuk.text) : <String>[],
    );
    try {
      await ProdukService.simpan(produk);
      if (!mounted) return;
      Navigator.pop(
        context,
        _edit ? 'Produk diperbarui' : 'Produk ditambahkan',
      );
    } catch (_) {
      if (mounted) {
        setState(() {
          _menyimpan = false;
          _error = 'Produk belum tersimpan. Periksa internet dan akses admin.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final custom = _kategori == 'Custom';
    return HalamanScaffold(
      appBar: AppBar(title: Text(_edit ? 'Ubah Produk' : 'Tambah Produk')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: GambarProduk(
                      sumber: _gambarTerpilih,
                      lebar: 140,
                      tinggi: 140,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _menyimpan ? null : _pilihFoto,
                  icon: const Icon(Icons.image_outlined),
                  label: const Text('Pilih foto dari galeri'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _url,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'Atau alamat gambar (https://...)',
                  ),
                  onChanged: (_) => setState(() => _fotoUnggahan = ''),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nama,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Nama produk'),
                  validator: validasiNama,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final k in const ['Standar', 'Custom'])
                      ChoiceChip(
                        label: Text(k),
                        selected: _kategori == k,
                        onSelected: (_) {
                          setState(() {
                            _kategori = k;
                            if (k == 'Custom') _mulaiDari = true;
                          });
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _harga,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Harga (Rp)',
                    hintText: '15000',
                  ),
                  validator: validasiHarga,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Tampilkan "Mulai dari"'),
                  value: _mulaiDari,
                  onChanged: (nilai) => setState(() => _mulaiDari = nilai),
                ),
                TextFormField(
                  controller: _deskripsi,
                  keyboardType: TextInputType.multiline,
                  minLines: 3,
                  maxLines: 6,
                  decoration: const InputDecoration(labelText: 'Deskripsi'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _warna,
                  decoration: const InputDecoration(
                    labelText: 'Pilihan warna',
                    helperText: 'Pisahkan dengan koma, contoh: Pink, Biru',
                  ),
                  validator:
                      (nilai) =>
                          pisahDaftar(nilai ?? '').isEmpty
                              ? 'Isi minimal satu warna'
                              : null,
                ),
                if (custom) ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _bentuk,
                    decoration: const InputDecoration(
                      labelText: 'Pilihan bentuk',
                      helperText: 'Pisahkan dengan koma, contoh: Hati, Bintang',
                    ),
                  ),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: const TextStyle(color: Color(0xFFB3261E)),
                  ),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _menyimpan ? null : _simpan,
                  child:
                      _menyimpan
                          ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: warnaLatar,
                            ),
                          )
                          : Text(_edit ? 'Simpan Perubahan' : 'Tambah Produk'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
