import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/halte.dart';
import '../theme.dart';
import '../widgets/header_koridor.dart';

class AudioPage extends StatefulWidget {
  const AudioPage({super.key});

  @override
  State<AudioPage> createState() => _AudioPageState();
}

class _AudioPageState extends State<AudioPage> {
  final AudioPlayer audioPlayer = AudioPlayer();

  int selectedIndex = 0;
  bool isPlaying = false;
  bool isPaused = false;
  bool isMuted = false;
  Duration totalDuration = Duration.zero;
  Duration currentPosition = Duration.zero;

  @override
  void initState() {
    super.initState();

    // Stream listener total durasi audio
    audioPlayer.onDurationChanged.listen((durasi) {
      safeSetState(() {
        totalDuration = durasi;
      });
    });

    // Stream listener posisi detik audio saat ini
    audioPlayer.onPositionChanged.listen((posisi) {
      safeSetState(() {
        currentPosition = posisi;
      });
    });

    // Reset status saat audio selesai diputar
    audioPlayer.onPlayerComplete.listen((event) {
      safeSetState(() {
        isPlaying = false;
        isPaused = false;
        currentPosition = Duration.zero;
      });
    });
  }

  // Cek mounted sebelum setState agar tidak error setelah widget dibuang
  void safeSetState(VoidCallback aksi) {
    if (mounted) {
      setState(aksi);
    }
  }

  @override
  void dispose() {
    // Bebaskan memori audioPlayer untuk mencegah memory leak
    audioPlayer.dispose();
    super.dispose();
  }

  Future<void> playHalte(int index) async {
    try {
      if (index == selectedIndex && isPaused) {
        // Lanjutkan dari detik terakhir
        await audioPlayer.resume();
      } else {
        await audioPlayer.stop();
        safeSetState(() {
          selectedIndex = index;
          currentPosition = Duration.zero;
          totalDuration = Duration.zero;
        });
        await audioPlayer.play(AssetSource(daftarHalte[index].pathAudio));
      }
      safeSetState(() {
        isPlaying = true;
        isPaused = false;
      });
    } catch (e) {
      safeSetState(() {
        isPlaying = false;
        isPaused = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(
              'Gagal memutar ${daftarHalte[index].pathAudio}. '
              'Pastikan file ada di folder assets/audio/',
            ),
          ),
        );
      }
    }
  }

  Future<void> pauseHalte() async {
    // pause() menyimpan posisi detik terakhir
    await audioPlayer.pause();
    safeSetState(() {
      isPlaying = false;
      isPaused = true;
    });
  }

  Future<void> stopHalte() async {
    // stop() mengembalikan posisi ke 00:00
    await audioPlayer.stop();
    safeSetState(() {
      isPlaying = false;
      isPaused = false;
      currentPosition = Duration.zero;
    });
  }

  Future<void> toggleMute() async {
    if (isMuted) {
      await audioPlayer.setVolume(1.0);
    } else {
      await audioPlayer.setVolume(0.0);
    }
    safeSetState(() {
      isMuted = !isMuted;
    });
  }

  String formatDuration(Duration d) {
    String menit = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    String detik = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$menit:$detik';
  }

  @override
  Widget build(BuildContext context) {
    // LayoutBuilder: memilih tata letak berdasarkan lebar layar
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool layarLebar = constraints.maxWidth >= 840;
        final Widget header = HeaderKoridor(
          judul: 'Koridor 1 Blok M - Kota',
          subjudul: 'Pengumuman audio kedatangan bus di tiap halte',
          ikon: Icons.campaign,
          info: '${daftarHalte.length} Halte',
          ringkas: !layarLebar,
        );

        if (layarLebar) {
          // Layar lebar (laptop/tablet): daftar di kiri, pemutar di kanan
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          header,
                          const SizedBox(height: 20),
                          Expanded(child: buildDaftarHalte()),
                        ],
                      ),
                    ),
                    const SizedBox(width: 24),
                    SizedBox(width: 380, child: buildPanelPemutar()),
                  ],
                ),
              ),
            ),
          );
        }

        // Layar kecil (HP): header, daftar, pemutar menempel di bawah
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: header,
            ),
            Expanded(child: buildDaftarHalte()),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: buildPanelPemutar(),
            ),
          ],
        );
      },
    );
  }

  // Daftar halte dengan gaya timeline rute bus
  Widget buildDaftarHalte() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: daftarHalte.length,
      itemBuilder: (context, index) {
        final Halte halte = daftarHalte[index];
        final bool aktif = index == selectedIndex;
        final bool pertama = index == 0;
        final bool terakhir = index == daftarHalte.length - 1;
        final Color warnaGaris = AppColors.biru.withValues(alpha: 0.25);

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 36,
                child: Column(
                  children: [
                    Expanded(
                      child: Container(
                        width: 3,
                        color: pertama ? Colors.transparent : warnaGaris,
                      ),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: 30,
                      height: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: aktif ? AppColors.oranye : Colors.white,
                        border: Border.all(
                          color: aktif ? AppColors.oranye : AppColors.biru,
                          width: 2,
                        ),
                      ),
                      child: Text(
                        '${halte.urutan}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: aktif ? Colors.white : AppColors.biru,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        width: 3,
                        color: terakhir ? Colors.transparent : warnaGaris,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Material(
                    color: aktif
                        ? AppColors.biru.withValues(alpha: 0.08)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        playHalte(index);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: aktif
                                ? AppColors.biru
                                : Colors.black.withValues(alpha: 0.06),
                            width: aktif ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    halte.nama,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: aktif
                                          ? AppColors.biru
                                          : AppColors.biruTua,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    halte.keterangan,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: AppColors.teksAbu,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              aktif && isPlaying
                                  ? Icons.graphic_eq
                                  : Icons.play_circle_outline,
                              color: aktif ? AppColors.oranye : AppColors.teksAbu,
                              size: 28,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Panel pemutar: judul, Slider seek, tombol Mute / Play-Pause / Stop
  Widget buildPanelPemutar() {
    final Halte halte = daftarHalte[selectedIndex];
    final double maksDetik = totalDuration.inSeconds > 0
        ? totalDuration.inSeconds.toDouble()
        : 1.0;
    double posisiDetik = currentPosition.inSeconds.toDouble();
    if (posisiDetik > maksDetik) {
      posisiDetik = maksDetik;
    }

    final String status = isPlaying
        ? 'SEDANG DIPUTAR'
        : (isPaused ? 'DIJEDA' : 'SIAP DIPUTAR');
    final Color warnaStatus = isPlaying ? AppColors.oranye : AppColors.teksAbu;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: warnaStatus.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 1,
                    fontWeight: FontWeight.bold,
                    color: warnaStatus,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                'Halte ${halte.urutan}/${daftarHalte.length}',
                style: const TextStyle(fontSize: 12, color: AppColors.teksAbu),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            halte.nama,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.biruTua,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            halte.keterangan,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, color: AppColors.teksAbu),
          ),
          const SizedBox(height: 8),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              activeTrackColor: AppColors.biru,
              inactiveTrackColor: AppColors.biru.withValues(alpha: 0.15),
              thumbColor: AppColors.oranye,
              overlayColor: AppColors.oranye.withValues(alpha: 0.2),
            ),
            child: Slider(
              min: 0,
              max: maksDetik,
              value: posisiDetik,
              onChanged: (nilaiBaru) async {
                // Lompat ke detik pilihan menggunakan seek()
                await audioPlayer.seek(Duration(seconds: nilaiBaru.toInt()));
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  formatDuration(currentPosition),
                  style: const TextStyle(fontSize: 12, color: AppColors.teksAbu),
                ),
                Text(
                  formatDuration(totalDuration),
                  style: const TextStyle(fontSize: 12, color: AppColors.teksAbu),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton.filledTonal(
                onPressed: toggleMute,
                tooltip: isMuted ? 'Bunyikan' : 'Bisukan',
                icon: Icon(isMuted ? Icons.volume_off : Icons.volume_up),
              ),
              buildTombolPlayPause(),
              IconButton.filledTonal(
                onPressed: stopHalte,
                tooltip: 'Stop',
                icon: const Icon(Icons.stop_rounded),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildTombolPlayPause() {
    return Tooltip(
      message: isPlaying ? 'Pause' : 'Play',
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () {
          if (isPlaying) {
            pauseHalte();
          } else {
            playHalte(selectedIndex);
          }
        },
        child: Ink(
          width: 68,
          height: 68,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppColors.gradienUtama,
            boxShadow: [
              BoxShadow(
                color: AppColors.biru.withValues(alpha: 0.4),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Icon(
            isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
            color: Colors.white,
            size: 38,
          ),
        ),
      ),
    );
  }
}