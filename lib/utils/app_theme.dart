import 'package:flutter/material.dart';

// Warna diambil dari logo AmeKey.
const Color warnaGelap = Color(0xFF0F5251);
const Color warnaUtama = Color(0xFF1FA391);
const Color warnaTerang = Color(0xFF7ED8C6);
const Color warnaLatar = Color(0xFFFAF8F3);
const Color warnaMint = Color(0xFFE4F2ED);

/// Tema aplikasi: warna AmeKey, AppBar bersih, tombol dan kolom isian membulat.
ThemeData buatTema() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: warnaUtama),
    scaffoldBackgroundColor: warnaLatar,
    appBarTheme: const AppBarTheme(
      backgroundColor: warnaLatar,
      foregroundColor: warnaGelap,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: warnaGelap,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: warnaUtama,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}
