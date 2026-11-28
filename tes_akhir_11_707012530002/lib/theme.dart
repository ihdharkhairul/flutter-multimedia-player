import 'package:flutter/material.dart';

// Palet warna aplikasi bernuansa Transjakarta (biru dan oranye)
class AppColors {
  static const Color biru = Color(0xFF0B4EA2);
  static const Color biruTua = Color(0xFF062A5C);
  static const Color oranye = Color(0xFFF7941D);
  static const Color hijau = Color(0xFF16A34A);
  static const Color latar = Color(0xFFF2F5FA);
  static const Color teksAbu = Color(0xFF6B7A90);

  static const LinearGradient gradienUtama = LinearGradient(
    colors: [biruTua, biru],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}