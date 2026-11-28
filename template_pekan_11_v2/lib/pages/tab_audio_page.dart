import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/jadwal_bel.dart';

class TabAudioPage extends StatefulWidget {
  @override
  State<TabAudioPage> createState() {
    return _TabAudioPageState();
  }
}

class _TabAudioPageState extends State<TabAudioPage> {
  // TODO 3: Deklarasikan instance AudioPlayer
  final AudioPlayer audioPlayer = AudioPlayer();

  bool isPlaying = false;
  bool isMuted = false;
  Duration totalDuration = Duration.zero;
  Duration currentPosition = Duration.zero;
  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();

    // TODO 4: Stream listener total durasi audio
    audioPlayer.onDurationChanged.listen((durasi) {
      safeSetState(() { totalDuration = durasi; });
    });

    // TODO 5: Stream listener posisi detik audio saat ini
    audioPlayer.onPositionChanged.listen((posisi) {
      safeSetState(() { currentPosition = posisi; });
    });

    // TODO 6: Reset status dan posisi saat audio selesai
    audioPlayer.onPlayerComplete.listen((event) {
      safeSetState(() {
        isPlaying = false;
        currentPosition = Duration.zero;
      });
    });
  }

  // TODO 12: Cek kondisi mounted sebelum memanggil setState()
  void safeSetState(VoidCallback aksi) {
    if (mounted) {
      setState(aksi);
    }
  }

  @override
  void dispose() {
    // TODO 13: Bebaskan memori audioPlayer sebelum super.dispose()
    audioPlayer.dispose();
    super.dispose();
  }

  Future<void> playBel(String pathAudio) async {
    // TODO 7: Putar local asset dengan AssetSource(pathAudio)
    await audioPlayer.play(AssetSource(pathAudio));
    setState(() { isPlaying = true; });
  }

  Future<void> pauseBel() async {
    // TODO 8: Jeda audio tanpa mereset posisi detik
    await audioPlayer.pause();
    setState(() { isPlaying = false; });
  }

  Future<void> stopBel() async {
    // TODO 9: Hentikan audio dan reset currentPosition ke Duration.zero
    await audioPlayer.stop();
    setState(() { isPlaying = false; currentPosition = Duration.zero; });
  }

  Widget buildDurationSlider() {
    double maksDetik = totalDuration.inSeconds.toDouble();
    double posisiDetik = currentPosition.inSeconds.toDouble();
    if (posisiDetik > maksDetik) {
      posisiDetik = maksDetik;
    }
    return Slider(
      min: 0,
      max: maksDetik > 0 ? maksDetik : 1,
      value: posisiDetik,
      onChanged: (nilaiBaru) async {
        // TODO 10: Lompat ke detik pilihan menggunakan seek()
        await audioPlayer.seek(Duration(seconds: nilaiBaru.toInt()));
      },
    );
  }

  Future<void> toggleMute() async {
    if (isMuted) {
      await audioPlayer.setVolume(1.0);
    } else {
      // TODO 11: Matikan suara dengan setVolume(0.0)
      await audioPlayer.setVolume(0.0);
    }
    setState(() { isMuted = !isMuted; });
  }

  String formatDuration(Duration d) {
    String menit = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    String detik = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$menit:$detik';
  }

  @override
  Widget build(BuildContext context) {
    String activeTitle = daftarJadwalBel.isNotEmpty
        ? daftarJadwalBel[selectedIndex].namaBel
        : 'Belum ada jadwal bel';
    String activePath = daftarJadwalBel.isNotEmpty
        ? daftarJadwalBel[selectedIndex].pathAudio
        : '';

    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Daftar Audio',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              itemCount: daftarJadwalBel.length,
              itemBuilder: (context, index) {
                JadwalBel item = daftarJadwalBel[index];
                return Card(
                  child: ListTile(
                    leading: Icon(Icons.notifications, color: Color(0xFF0F766E)),
                    title: Text(item.namaBel),
                    subtitle: Text(item.waktu),
                    selected: index == selectedIndex,
                    onTap: () {
                      setState(() {
                        selectedIndex = index;
                      });
                      playBel(item.pathAudio);
                    },
                  ),
                );
              },
            ),
          ),
          Card(
            elevation: 3,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    activeTitle,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text('${formatDuration(currentPosition)} / ${formatDuration(totalDuration)}'),
                  buildDurationSlider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          if (isPlaying) {
                            pauseBel();
                          } else {
                            playBel(activePath);
                          }
                        },
                        icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
                        label: Text(isPlaying ? 'Pause' : 'Play'),
                      ),
                      SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: () {
                          stopBel();
                        },
                        icon: Icon(Icons.stop),
                        label: Text('Stop'),
                      ),
                      SizedBox(width: 8),
                      IconButton(
                        onPressed: () {
                          toggleMute();
                        },
                        icon: Icon(isMuted ? Icons.volume_off : Icons.volume_up),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
