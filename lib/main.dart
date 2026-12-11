import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/keranjang_provider.dart';
import 'screens/auth_gate.dart';
import 'screens/firebase_belum_siap_screen.dart';
import 'utils/app_theme.dart';
import 'utils/firebase_cek.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!firebaseSudahDiatur()) {
    runApp(const AmekeyApp(home: FirebaseBelumSiapScreen()));
    return;
  }
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const AmekeyApp());
}

/// Aplikasi AmeKey Store: toko gantungan kunci pintar berbasis QR Code.
/// Berjalan di Android dan Web (Chrome).
class AmekeyApp extends StatelessWidget {
  const AmekeyApp({super.key, this.home = const AuthGate()});

  /// Halaman awal. Bawaannya [AuthGate]; dapat diganti saat pengujian widget.
  final Widget home;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => KeranjangProvider(),
      child: MaterialApp(
        title: 'AmeKey Store',
        debugShowCheckedModeBanner: false,
        theme: buatTema(),
        home: home,
      ),
    );
  }
}
