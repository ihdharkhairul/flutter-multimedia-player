import 'package:flutter/material.dart';
import 'pages/audio_page.dart';
import 'pages/video_page.dart';
import 'theme.dart';

void main() {
  runApp(const TransjakartaApp());
}

class TransjakartaApp extends StatelessWidget {
  const TransjakartaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Layanan Penumpang Transjakarta',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: AppColors.biru,
        scaffoldBackgroundColor: AppColors.latar,
      ),
      home: const BerandaPage(),
    );
  }
}

class BerandaPage extends StatefulWidget {
  const BerandaPage({super.key});

  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  int indeksTab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        foregroundColor: Colors.white,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.gradienUtama),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.oranye,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.directions_bus_filled, color: Colors.white),
            ),
            const SizedBox(width: 12),
            const Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Layanan Penumpang',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Transjakarta - Koridor 1',
                    style: TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      // AnimatedSwitcher: transisi halus saat pindah tab.
      // Halaman lama di-dispose sehingga audio/video ikut berhenti.
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: indeksTab == 0
            ? const AudioPage(key: ValueKey('audio'))
            : const VideoPage(key: ValueKey('video')),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: indeksTab,
        onTap: (indeksBaru) {
          setState(() {
            indeksTab = indeksBaru;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: AppColors.biru,
        unselectedItemColor: AppColors.teksAbu,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.campaign_outlined),
            activeIcon: Icon(Icons.campaign),
            label: 'Audio Halte',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.smart_display_outlined),
            activeIcon: Icon(Icons.smart_display),
            label: 'Video Panduan',
          ),
        ],
      ),
    );
  }
}