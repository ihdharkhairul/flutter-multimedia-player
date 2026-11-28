import 'package:flutter/material.dart';
import '../theme.dart';

// Banner bergradien di bagian atas setiap halaman
class HeaderKoridor extends StatelessWidget {
  final String judul;
  final String subjudul;
  final IconData ikon;
  final String info;
  final bool ringkas;

  const HeaderKoridor({
    super.key,
    required this.judul,
    required this.subjudul,
    required this.ikon,
    required this.info,
    this.ringkas = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(ringkas ? 16 : 24),
      decoration: BoxDecoration(
        gradient: AppColors.gradienUtama,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.biru.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(ringkas ? 10 : 14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(ikon, color: Colors.white, size: ringkas ? 24 : 32),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  judul,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: ringkas ? 16 : 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subjudul,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.oranye,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              info,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}