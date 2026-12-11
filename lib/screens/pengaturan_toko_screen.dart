import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/pengaturan_toko.dart';
import '../services/toko_service.dart';
import '../utils/app_theme.dart';
import '../utils/teks_pesanan.dart';
import '../utils/validator.dart';
import '../widgets/halaman_scaffold.dart';

/// Admin mengisi rekening tujuan transfer dan nomor WhatsApp toko.
class PengaturanTokoScreen extends StatelessWidget {
  const PengaturanTokoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return HalamanScaffold(
      appBar: AppBar(title: const Text('Pengaturan Toko')),
      body: FutureBuilder<PengaturanToko>(
        future: TokoService.ambil(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: warnaUtama),
            );
          }
          return _FormToko(awal: snapshot.data!);
        },
      ),
    );
  }
}

class _FormToko extends StatefulWidget {
  const _FormToko({required this.awal});

  final PengaturanToko awal;

  @override
  State<_FormToko> createState() => _FormTokoState();
}

class _FormTokoState extends State<_FormToko> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _bank;
  late final TextEditingController _rekening;
  late final TextEditingController _atasNama;
  late final TextEditingController _wa;
  bool _menyimpan = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final a = widget.awal;
    final diisi = a.rekeningSudahDiisi;
    _bank = TextEditingController(text: diisi ? a.namaBank : '');
    _rekening = TextEditingController(text: diisi ? a.nomorRekening : '');
    _atasNama = TextEditingController(text: diisi ? a.atasNama : '');
    _wa = TextEditingController(text: a.nomorWa);
  }

  @override
  void dispose() {
    _bank.dispose();
    _rekening.dispose();
    _atasNama.dispose();
    _wa.dispose();
    super.dispose();
  }

  String? _validasiWa(String? nilai) {
    if ((nilai ?? '').trim().isEmpty) return null;
    return validasiNoHp(nilai);
  }

  Future<void> _simpan() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    setState(() {
      _menyimpan = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await TokoService.simpan(
        PengaturanToko(
          namaBank: _bank.text.trim(),
          nomorRekening: _rekening.text.trim(),
          atasNama: _atasNama.text.trim(),
          nomorWa: _wa.text.trim().isEmpty ? '' : normalisasiNomor(_wa.text),
        ),
      );
      messenger.showSnackBar(
        const SnackBar(content: Text('Pengaturan toko tersimpan')),
      );
      navigator.pop();
    } catch (_) {
      if (mounted) {
        setState(() {
          _menyimpan = false;
          _error = 'Belum tersimpan. Periksa internet dan akses admin.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Rekening tujuan transfer',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _bank,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Nama bank atau e-wallet',
                ),
                validator:
                    (nilai) =>
                        (nilai ?? '').trim().isEmpty
                            ? 'Nama bank wajib diisi'
                            : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _rekening,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(labelText: 'Nomor rekening'),
                validator: validasiNomorRekening,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _atasNama,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Atas nama pemilik rekening',
                ),
                validator: validasiNama,
              ),
              const SizedBox(height: 20),
              const Text(
                'WhatsApp toko',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _wa,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Nomor WhatsApp (opsional)',
                  helperText:
                      'Contoh: 081234567890. Bila kosong, dipakai tautan '
                      'WhatsApp Business bawaan.',
                ),
                validator: _validasiWa,
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: Color(0xFFB3261E))),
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
                        : const Text('Simpan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
