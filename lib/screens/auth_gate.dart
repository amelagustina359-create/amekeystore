import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../utils/app_theme.dart';
import 'admin_screen.dart';
import 'beranda_screen.dart';
import 'login_screen.dart';

/// Pintu masuk aplikasi: memeriksa status login lewat
/// `FirebaseAuth.instance.authStateChanges()` dan mengarahkan sesuai peran.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService.statusLogin,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _Memuat();
        }
        final user = snapshot.data;
        if (user == null) {
          return const LoginScreen();
        }
        return StreamBuilder<String>(
          stream: AuthService.peran(user.uid),
          builder: (context, peran) {
            if (!peran.hasData &&
                peran.connectionState == ConnectionState.waiting) {
              return const _Memuat();
            }
            return peran.data == 'admin'
                ? const AdminScreen()
                : const BerandaScreen();
          },
        );
      },
    );
  }
}

class _Memuat extends StatelessWidget {
  const _Memuat();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator(color: warnaUtama)),
    );
  }
}
