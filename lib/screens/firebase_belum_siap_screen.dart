import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

/// Ditampilkan bila Firebase belum dikonfigurasi, agar tidak sekadar crash.
class FirebaseBelumSiapScreen extends StatelessWidget {
  const FirebaseBelumSiapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Firebase belum dikonfigurasi.\n\n'
              'Isi lib/firebase_options.dart atau jalankan '
              '"flutterfire configure", lalu jalankan ulang aplikasi. '
              'Lihat PANDUAN_TAHAP2.md.',
              textAlign: TextAlign.center,
              style: TextStyle(color: warnaGelap),
            ),
          ),
        ),
      ),
    );
  }
}
