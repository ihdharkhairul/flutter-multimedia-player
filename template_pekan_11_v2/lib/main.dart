import 'package:flutter/material.dart';
import 'pages/tab_audio_page.dart';
import 'pages/tab_video_page.dart';

void main() {
  runApp(BelSekolahApp());
}

class BelSekolahApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Bel Sekolah Digital',
      theme: ThemeData(
        colorSchemeSeed: Color(0xFF0F766E),
        scaffoldBackgroundColor: Color(0xFFF8FAFC),
        useMaterial3: true,
      ),
      home: BerandaBelPage(),
    );
  }
}

class BerandaBelPage extends StatefulWidget {
  @override
  State<BerandaBelPage> createState() {
    return _BerandaBelPageState();
  }
}

class _BerandaBelPageState extends State<BerandaBelPage> {
  int indeksTab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Bel Sekolah Digital'),
        backgroundColor: Color(0xFF0F766E),
        foregroundColor: Colors.white,
      ),
      body: indeksTab == 0 ? TabAudioPage() : TabVideoPage(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: indeksTab,
        onTap: (indeksBaru) {
          setState(() {
            indeksTab = indeksBaru;
          });
        },
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications_active),
            label: 'Bel Audio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.ondemand_video),
            label: 'Video Sekolah',
          ),
        ],
      ),
    );
  }
}
