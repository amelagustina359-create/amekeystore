import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../providers/keranjang_provider.dart';

/// Login, daftar, logout, dan pembacaan peran (pembeli/admin).
class AuthService {
  AuthService._();

  static FirebaseAuth get _auth => FirebaseAuth.instance;

  /// Status login. Firebase memulihkan sesi otomatis saat aplikasi dibuka lagi.
  static Stream<User?> get statusLogin => _auth.authStateChanges();

  /// Peran pengguna dari dokumen `users/{uid}`. Bila belum ada, dianggap pembeli.
  static Stream<String> peran(String uid) {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((s) => s.data()?['role'] as String? ?? 'pembeli');
  }

  static Future<void> masuk(String email, String sandi) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: sandi,
    );
  }

  /// Membuat akun pembeli. Peran admin hanya bisa diatur lewat Firebase Console.
  static Future<void> daftar({
    required String nama,
    required String email,
    required String sandi,
  }) async {
    final kredensial = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: sandi,
    );
    final user = kredensial.user;
    if (user == null) return;
    await user.updateDisplayName(nama.trim());
    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'nama': nama.trim(),
      'email': email.trim(),
      'role': 'pembeli',
      'dibuat': Timestamp.now(),
    });
  }

  static Future<void> keluar() async {
    keranjang.kosongkan();
    await _auth.signOut();
  }

  static String pesanError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Email atau kata sandi salah. Periksa lagi lalu coba masuk.';
      case 'invalid-email':
        return 'Format email tidak benar.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan masuk.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah. Gunakan minimal 6 karakter.';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet. Periksa jaringanmu.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.';
      default:
        return 'Terjadi kesalahan. Coba lagi.';
    }
  }
}
