import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/pesanan.dart';
import '../services/pesanan_service.dart';
import '../utils/app_theme.dart';
import '../widgets/pesanan_card.dart';
import '../widgets/halaman_scaffold.dart';

/// Riwayat transaksi milik pembeli yang sedang login (dibaca dari Firestore).
class RiwayatScreen extends StatelessWidget {
  const RiwayatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return HalamanScaffold(
      appBar: AppBar(title: const Text('Riwayat Transaksi')),
      body:
          uid == null
              ? const Center(child: Text('Silakan masuk terlebih dahulu'))
              : StreamBuilder<List<Pesanan>>(
                stream: PesananService.riwayatSaya(uid),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(
                      child: Text('Riwayat gagal dimuat. Coba lagi nanti.'),
                    );
                  }
                  if (!snapshot.hasData) {
                    return const Center(
                      child: CircularProgressIndicator(color: warnaUtama),
                    );
                  }
                  final daftar = snapshot.data!;
                  if (daftar.isEmpty) {
                    return const Center(child: Text('Belum ada transaksi'));
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: daftar.length,
                    itemBuilder:
                        (context, i) => PesananCard(pesanan: daftar[i]),
                  );
                },
              ),
    );
  }
}
