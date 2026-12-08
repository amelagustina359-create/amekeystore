import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../utils/app_theme.dart';
import '../utils/validator.dart';
import '../widgets/halaman_scaffold.dart';

/// Halaman masuk dan daftar akun pembeli.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _sandi = TextEditingController();

  bool _modeDaftar = false;
  bool _memuat = false;
  bool _sembunyikan = true;
  String? _error;

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    _sandi.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    setState(() {
      _memuat = true;
      _error = null;
    });
    try {
      if (_modeDaftar) {
        await AuthService.daftar(
          nama: _nama.text,
          email: _email.text,
          sandi: _sandi.text,
        );
      } else {
        await AuthService.masuk(_email.text, _sandi.text);
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => _error = AuthService.pesanError(e));
    } catch (_) {
      if (mounted) {
        setState(() {
          _error =
              'Terjadi kesalahan. Periksa koneksi internet lalu coba lagi.';
        });
      }
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return HalamanScaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Image.asset(
                    'assets/images/logo.png',
                    width: 140,
                    height: 140,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'AmeKey Store',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: warnaGelap,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Terhubung, Ditemukan, Kembali.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: warnaUtama),
                  ),
                  const SizedBox(height: 24),
                  if (_modeDaftar) ...[
                    TextFormField(
                      controller: _nama,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(labelText: 'Nama'),
                      validator: validasiNama,
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: validasiEmail,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _sandi,
                    obscureText: _sembunyikan,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _kirim(),
                    decoration: InputDecoration(
                      labelText: 'Kata sandi',
                      suffixIcon: IconButton(
                        icon: Icon(
                          _sembunyikan
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: () {
                          setState(() => _sembunyikan = !_sembunyikan);
                        },
                      ),
                    ),
                    validator: validasiSandi,
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFDECEA),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _error!,
                        style: const TextStyle(color: Color(0xFFB3261E)),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _memuat ? null : _kirim,
                    child:
                        _memuat
                            ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                            : Text(_modeDaftar ? 'Daftar' : 'Masuk'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed:
                        _memuat
                            ? null
                            : () {
                              setState(() {
                                _modeDaftar = !_modeDaftar;
                                _error = null;
                              });
                            },
                    child: Text(
                      _modeDaftar
                          ? 'Sudah punya akun? Masuk'
                          : 'Belum punya akun? Daftar',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
