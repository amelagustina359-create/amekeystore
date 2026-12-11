import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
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

  static const _krem = Color(0xFFFAF8F3);
  static const _putih = Color(0xFFFFFFFF);
  static const _toska = Color(0xFF1FA391);
  static const _gelap = Color(0xFF243B38);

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
      if (mounted) {
        setState(() => _error = AuthService.pesanError(e));
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error =
              'Terjadi kesalahan. Periksa koneksi internet lalu coba lagi.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _memuat = false);
      }
    }
  }

  // Identitas toko untuk tampilan laptop dan HP.
  Widget _branding({required bool desktop}) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: EdgeInsets.all(desktop ? 20 : 10),
          decoration: BoxDecoration(
            color: _putih,
            borderRadius: BorderRadius.circular(desktop ? 28 : 22),
            boxShadow: [
              BoxShadow(
                color: _gelap.withValues(alpha: 0.06),
                blurRadius: 20,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Image.asset(
            'assets/images/logo.png',
            width: desktop ? 155 : 82,
            height: desktop ? 155 : 82,
            fit: BoxFit.contain,
          ),
        ),
        SizedBox(height: desktop ? 22 : 12),
        Text(
          'AmeKey Store',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: desktop ? 32 : 23,
            fontWeight: FontWeight.bold,
            color: _gelap,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          'Terhubung, Ditemukan, Kembali.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: desktop ? 15 : 12,
            fontWeight: FontWeight.w600,
            color: _toska,
          ),
        ),
        if (desktop) ...[
          const SizedBox(height: 18),
          const Text(
            'Smart QR Keychain',
            style: TextStyle(fontSize: 14, color: _gelap),
          ),
        ],
      ],
    );
  }

  // Form masuk dan pendaftaran.
  Widget _formLogin() {
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _modeDaftar ? 'Buat Akun' : 'Selamat Datang!',
            style: const TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.bold,
              color: _gelap,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            _modeDaftar
                ? 'Daftarkan akun untuk mulai menggunakan AmeKey Store.'
                : 'Masuk ke akunmu dan mulai berbelanja.',
            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              color: _gelap.withValues(alpha: 0.65),
            ),
          ),
          const SizedBox(height: 24),

          if (_modeDaftar) ...[
            TextFormField(
              controller: _nama,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nama lengkap',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: validasiNama,
            ),
            const SizedBox(height: 14),
          ],

          TextFormField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            validator: validasiEmail,
          ),
          const SizedBox(height: 14),

          TextFormField(
            controller: _sandi,
            obscureText: _sembunyikan,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _kirim(),
            decoration: InputDecoration(
              labelText: 'Kata sandi',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(
                  _sembunyikan
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () {
                  setState(() {
                    _sembunyikan = !_sembunyikan;
                  });
                },
              ),
            ),
            validator: validasiSandi,
          ),

          if (_error != null) ...[
            const SizedBox(height: 14),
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

          const SizedBox(height: 22),

          SizedBox(
            height: 50,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _toska,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              onPressed: _memuat ? null : _kirim,
              child:
                  _memuat
                      ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                      : Text(
                        _modeDaftar ? 'Daftar Sekarang' : 'Masuk',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
            ),
          ),

          const SizedBox(height: 10),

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
              style: const TextStyle(
                color: _toska,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return HalamanScaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final desktop = constraints.maxWidth >= 850;

            // Tampilan laptop: branding di kiri, login di kanan.
            if (desktop) {
              return Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(28),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1000),
                    child: Container(
                      padding: const EdgeInsets.all(36),
                      decoration: BoxDecoration(
                        color: _putih,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: _gelap.withValues(alpha: 0.06),
                            blurRadius: 25,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(28),
                              decoration: BoxDecoration(
                                color: _krem,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: _branding(desktop: true),
                            ),
                          ),
                          const SizedBox(width: 55),
                          Expanded(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 390),
                              child: _formLogin(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }

            // Tampilan HP: logo kecil dan form sederhana.
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _branding(desktop: false),
                      const SizedBox(height: 35),
                      _formLogin(),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
