import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../models/qr_profil.dart';
import '../services/qr_service.dart';
import '../utils/app_theme.dart';
import '../utils/format.dart';
import '../utils/qr_tautan.dart';
import '../utils/validator.dart';
import '../widgets/halaman_scaffold.dart';

/// QR Profil: pemilik mengisi data yang boleh dilihat penemu, memberi
/// persetujuan, lalu QR diaktifkan. Persetujuan dapat dicabut kapan saja.
class QrProfilScreen extends StatelessWidget {
  const QrProfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return HalamanScaffold(
      appBar: AppBar(title: const Text('QR Profil Saya')),
      body:
          uid == null
              ? const Center(child: Text('Silakan masuk terlebih dahulu'))
              : StreamBuilder<QrProfil?>(
                stream: QrService.profilSaya(uid),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(
                      child: Text('QR Profil gagal dimuat. Coba lagi nanti.'),
                    );
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: warnaUtama),
                    );
                  }
                  return _FormQr(uid: uid, profil: snapshot.data);
                },
              ),
    );
  }
}

class _FormQr extends StatefulWidget {
  const _FormQr({required this.uid, required this.profil});

  final String uid;
  final QrProfil? profil;

  @override
  State<_FormQr> createState() => _FormQrState();
}

class _FormQrState extends State<_FormQr> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _nama;
  late final TextEditingController _pesan;
  late final TextEditingController _wa;

  late bool _setuju;
  bool _menyimpan = false;
  String? _errorSetuju;
  String? _error;

  QrProfil? get _profil => widget.profil;
  bool get _aktif => _profil?.aktif ?? false;

  @override
  void initState() {
    super.initState();
    final p = widget.profil;
    _nama = TextEditingController(text: p?.nama ?? '');
    _pesan = TextEditingController(text: p?.pesan ?? '');
    _wa = TextEditingController(text: p?.noWa ?? '');
    _setuju = p?.persetujuan ?? false;
  }

  @override
  void dispose() {
    _nama.dispose();
    _pesan.dispose();
    _wa.dispose();
    super.dispose();
  }

  String? _validasiWa(String? nilai) {
    if ((nilai ?? '').trim().isEmpty) return null;
    return validasiNoHp(nilai);
  }

  Future<void> _simpan() async {
    FocusScope.of(context).unfocus();
    final formValid = _form.currentState!.validate();
    setState(() {
      _errorSetuju =
          _setuju ? null : 'Centang persetujuan agar QR dapat diaktifkan';
      _error = null;
    });
    if (!formValid || !_setuju) return;

    setState(() => _menyimpan = true);
    try {
      await QrService.aktifkan(
        id: _profil?.id,
        uid: widget.uid,
        nama: _nama.text.trim(),
        pesan: _pesan.text.trim(),
        noWa: _wa.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('QR Profil aktif')));
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'QR belum tersimpan. Periksa internet.');
      }
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  Future<void> _nonaktifkan() async {
    final id = _profil?.id;
    if (id == null) return;
    final yakin = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Nonaktifkan QR?'),
            content: const Text(
              'Persetujuanmu dicabut. Penemu tidak akan melihat data apa pun '
              'dan data pada QR ini dihapus.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Nonaktifkan'),
              ),
            ],
          ),
    );
    if (yakin != true) return;
    try {
      await QrService.nonaktifkan(id);
      if (!mounted) return;
      setState(() {
        _nama.clear();
        _pesan.clear();
        _wa.clear();
        _setuju = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'QR belum dinonaktifkan. Periksa internet.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profil = _profil;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: warnaMint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text(
                  'Bila AmeKey-mu hilang, penemu cukup memindai QR untuk '
                  'melihat data yang kamu izinkan di bawah ini, lalu '
                  'menghubungimu.',
                  style: TextStyle(color: warnaGelap),
                ),
              ),
              if (_aktif && profil != null) ...[
                const SizedBox(height: 16),
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: QrImageView(
                      data: tautanTemu(profil.id),
                      size: 220,
                      backgroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'QR aktif'
                  '${profil.persetujuanPada == null ? '' : ' • persetujuan ${formatTanggal(profil.persetujuanPada!)}'}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: warnaUtama,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextButton.icon(
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    await Clipboard.setData(
                      ClipboardData(text: tautanTemu(profil.id)),
                    );
                    messenger.showSnackBar(
                      const SnackBar(content: Text('Tautan QR disalin')),
                    );
                  },
                  icon: const Icon(Icons.copy),
                  label: const Text('Salin tautan QR'),
                ),
              ],
              const SizedBox(height: 16),
              const Text(
                'Data yang akan ditampilkan ke penemu',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nama,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nama yang ditampilkan',
                ),
                validator: validasiNama,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _pesan,
                keyboardType: TextInputType.multiline,
                minLines: 2,
                maxLines: 3,
                maxLength: 200,
                decoration: const InputDecoration(
                  labelText: 'Pesan untuk penemu (opsional)',
                  hintText: 'Contoh: Tolong hubungi saya, terima kasih.',
                ),
              ),
              const SizedBox(height: 4),
              TextFormField(
                controller: _wa,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Nomor WhatsApp (opsional)',
                  hintText: '081234567890',
                ),
                validator: _validasiWa,
              ),
              const SizedBox(height: 8),
              const Text(
                'Hanya tiga isian di atas yang tampil. Alamat dan data akunmu '
                'tidak pernah ditampilkan. Jangan menulis alamat rumah di '
                'kolom pesan.',
                style: TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 12),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _setuju,
                onChanged: (nilai) {
                  setState(() {
                    _setuju = nilai ?? false;
                    if (_setuju) _errorSetuju = null;
                  });
                },
                title: const Text(
                  'Saya menyetujui data di atas ditampilkan kepada siapa pun yang '
                  'memindai QR AmeKey saya, dan dilihat oleh toko untuk '
                  'mencetak QR. Saya dapat mencabut persetujuan ini kapan saja.',
                  style: TextStyle(fontSize: 13),
                ),
              ),
              if (_errorSetuju != null)
                Text(
                  _errorSetuju!,
                  style: const TextStyle(color: Color(0xFFB3261E)),
                ),
              if (_error != null)
                Text(_error!, style: const TextStyle(color: Color(0xFFB3261E))),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _menyimpan ? null : _simpan,
                child:
                    _menyimpan
                        ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                        : Text(
                          _aktif ? 'Perbarui QR' : 'Simpan dan Aktifkan QR',
                        ),
              ),
              if (_aktif) ...[
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: _nonaktifkan,
                  child: const Text('Nonaktifkan QR dan hapus data'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
