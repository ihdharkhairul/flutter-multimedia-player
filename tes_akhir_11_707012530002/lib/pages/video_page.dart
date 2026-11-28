import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../models/video_panduan.dart';
import '../theme.dart';
import '../widgets/header_koridor.dart';

class VideoPage extends StatefulWidget {
  const VideoPage({super.key});

  @override
  State<VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<VideoPage> {
  VideoPlayerController? videoController;
  bool isReady = false;
  bool hasError = false;
  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    loadVideo(selectedIndex);
  }

  // Dipanggil setiap nilai controller berubah (posisi, buffering, dll)
  void perbaruiTampilan() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> loadVideo(int index) async {
    final VideoPanduan video = daftarVideo[index];
    final VideoPlayerController controllerBaru = video.isStreaming
        ? VideoPlayerController.networkUrl(Uri.parse(video.sumber))
        : VideoPlayerController.asset(video.sumber);
    videoController = controllerBaru;
    controllerBaru.addListener(perbaruiTampilan);

    try {
      // initialize() wajib dipanggil sebelum video bisa diputar
      await controllerBaru.initialize();
      if (!mounted || videoController != controllerBaru) {
        return;
      }
      setState(() {
        isReady = true;
      });
    } catch (e) {
      if (!mounted || videoController != controllerBaru) {
        return;
      }
      setState(() {
        hasError = true;
      });
    }
  }

  void gantiVideo(int index) {
    final VideoPlayerController? controllerLama = videoController;
    controllerLama?.removeListener(perbaruiTampilan);
    setState(() {
      selectedIndex = index;
      isReady = false;
      hasError = false;
      videoController = null;
    });
    // Controller lama dibuang setelah frame selesai agar tidak dipakai widget
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controllerLama?.dispose();
    });
    loadVideo(index);
  }

  void selectVideo(int index) {
    if (index == selectedIndex && !hasError) {
      return;
    }
    gantiVideo(index);
  }

  @override
  void dispose() {
    // Bebaskan memori videoController untuk mencegah memory leak
    videoController?.removeListener(perbaruiTampilan);
    videoController?.dispose();
    super.dispose();
  }

  void togglePlayPause() {
    final VideoPlayerController? c = videoController;
    if (!isReady || c == null) {
      return;
    }
    setState(() {
      if (c.value.isPlaying) {
        c.pause();
      } else {
        // Jika video sudah selesai, ulang dari awal
        if (c.value.position >= c.value.duration) {
          c.seekTo(Duration.zero);
        }
        c.play();
      }
    });
  }

  Future<void> seekSeconds(int offsetSeconds) async {
    final VideoPlayerController? c = videoController;
    if (!isReady || c == null) {
      return;
    }
    Duration targetPosition = c.value.position + Duration(seconds: offsetSeconds);
    if (targetPosition < Duration.zero) {
      targetPosition = Duration.zero;
    }
    if (targetPosition > c.value.duration) {
      targetPosition = c.value.duration;
    }
    await c.seekTo(targetPosition);
  }

  String formatDuration(Duration d) {
    String menit = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    String detik = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$menit:$detik';
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool layarLebar = constraints.maxWidth >= 840;
        final Widget header = HeaderKoridor(
          judul: 'Video Panduan Penumpang',
          subjudul: 'Tata cara tap kartu dan kondisi jalur koridor',
          ikon: Icons.smart_display,
          info: '${daftarVideo.length} Video',
          ringkas: !layarLebar,
        );

        if (layarLebar) {
          // Layar lebar: pemutar di kiri, daftar video di kanan
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            header,
                            const SizedBox(height: 20),
                            buildKartuPemutar(),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 24),
                    SizedBox(
                      width: 360,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          buildJudulDaftar(),
                          const SizedBox(height: 12),
                          Expanded(child: buildDaftarVideo(false)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        // Layar kecil: semua disusun vertikal dan bisa di-scroll
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            header,
            const SizedBox(height: 16),
            buildKartuPemutar(),
            const SizedBox(height: 20),
            buildJudulDaftar(),
            const SizedBox(height: 12),
            buildDaftarVideo(true),
          ],
        );
      },
    );
  }

  Widget buildKartuPemutar() {
    final VideoPanduan video = daftarVideo[selectedIndex];
    final VideoPlayerController? c = videoController;
    final bool sedangPutar = isReady && (c?.value.isPlaying ?? false);
    final bool sedangBuffering = c?.value.isBuffering ?? false;

    return Container(
      clipBehavior: Clip.antiAlias,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Container(
              color: Colors.black,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Video tampil sesuai aspect ratio aslinya
                  if (isReady && c != null)
                    Center(
                      child: AspectRatio(
                        aspectRatio: c.value.aspectRatio,
                        child: VideoPlayer(c),
                      ),
                    ),
                  if (!isReady && !hasError)
                    const Center(
                      child: CircularProgressIndicator(color: AppColors.oranye),
                    ),
                  if (hasError) buildPesanError(),
                  // Ketuk area video untuk Play/Pause
                  if (isReady)
                    Positioned.fill(
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: togglePlayPause,
                          child: AnimatedOpacity(
                            opacity: sedangPutar ? 0 : 1,
                            duration: const Duration(milliseconds: 200),
                            child: Center(
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.black.withValues(alpha: 0.45),
                                ),
                                child: const Icon(
                                  Icons.play_arrow_rounded,
                                  color: Colors.white,
                                  size: 48,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  // Indikator isBuffering di atas video
                  if (isReady && sedangBuffering)
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.oranye,
                              ),
                            ),
                            SizedBox(width: 10),
                            Text(
                              'Buffering...',
                              style: TextStyle(color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: buildLabelSumber(video.isStreaming),
                  ),
                ],
              ),
            ),
          ),
          // Progress bar video, bisa digeser (allowScrubbing)
          if (isReady && c != null)
            VideoProgressIndicator(
              c,
              allowScrubbing: true,
              padding: EdgeInsets.zero,
              colors: VideoProgressColors(
                playedColor: AppColors.oranye,
                bufferedColor: AppColors.biru.withValues(alpha: 0.3),
                backgroundColor: Colors.black12,
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        video.judul,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.biruTua,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    buildStatusChip(sedangBuffering),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  video.keterangan,
                  style: const TextStyle(fontSize: 13, color: AppColors.teksAbu),
                ),
                const SizedBox(height: 8),
                Text(
                  isReady && c != null
                      ? '${formatDuration(c.value.position)} / ${formatDuration(c.value.duration)}'
                      : '--:-- / --:--',
                  style: const TextStyle(fontSize: 12, color: AppColors.teksAbu),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton.filledTonal(
                      onPressed: () {
                        seekSeconds(-10);
                      },
                      tooltip: 'Mundur 10 detik',
                      icon: const Icon(Icons.replay_10_rounded),
                    ),
                    const SizedBox(width: 12),
                    FilledButton.icon(
                      onPressed: isReady ? togglePlayPause : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.biru,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 14,
                        ),
                      ),
                      icon: Icon(
                        sedangPutar ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      ),
                      label: Text(sedangPutar ? 'Pause' : 'Play'),
                    ),
                    const SizedBox(width: 12),
                    IconButton.filledTonal(
                      onPressed: () {
                        seekSeconds(10);
                      },
                      tooltip: 'Maju 10 detik',
                      icon: const Icon(Icons.forward_10_rounded),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildPesanError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, color: Colors.white70, size: 40),
            const SizedBox(height: 8),
            const Text(
              'Video gagal dimuat. Periksa koneksi internet.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70),
            ),
            TextButton(
              onPressed: () {
                gantiVideo(selectedIndex);
              },
              child: const Text(
                'Coba lagi',
                style: TextStyle(color: AppColors.oranye),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildLabelSumber(bool streaming) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: streaming ? Colors.redAccent : AppColors.biru,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            streaming ? Icons.wifi_rounded : Icons.sd_storage_rounded,
            color: Colors.white,
            size: 14,
          ),
          const SizedBox(width: 6),
          Text(
            streaming ? 'STREAMING' : 'LOKAL',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  // Chip status: Buffering / Siap / Memuat
  Widget buildStatusChip(bool sedangBuffering) {
    String teks;
    Color warna;
    if (hasError) {
      teks = 'Gagal';
      warna = Colors.redAccent;
    } else if (!isReady) {
      teks = 'Memuat';
      warna = AppColors.teksAbu;
    } else if (sedangBuffering) {
      teks = 'Buffering';
      warna = AppColors.oranye;
    } else {
      teks = 'Siap';
      warna = AppColors.hijau;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        teks,
        style: TextStyle(
          color: warna,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget buildJudulDaftar() {
    return const Text(
      'Daftar Video',
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: AppColors.biruTua,
      ),
    );
  }

  Widget buildDaftarVideo(bool menyatuDenganScroll) {
    return ListView.builder(
      shrinkWrap: menyatuDenganScroll,
      physics: menyatuDenganScroll ? const NeverScrollableScrollPhysics() : null,
      padding: EdgeInsets.zero,
      itemCount: daftarVideo.length,
      itemBuilder: (context, index) {
        final VideoPanduan item = daftarVideo[index];
        final bool aktif = index == selectedIndex;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Material(
            color: aktif ? AppColors.biru : Colors.white,
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () {
                selectVideo(index);
              },
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 64,
                      height: 48,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: aktif
                            ? Colors.white.withValues(alpha: 0.2)
                            : AppColors.biru.withValues(alpha: 0.1),
                      ),
                      child: Icon(
                        aktif ? Icons.equalizer_rounded : Icons.play_arrow_rounded,
                        color: aktif ? Colors.white : AppColors.biru,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.judul,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.bold,
                              color: aktif ? Colors.white : AppColors.biruTua,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.keterangan,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: aktif ? Colors.white70 : AppColors.teksAbu,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      item.isStreaming ? Icons.wifi_rounded : Icons.sd_storage_rounded,
                      size: 18,
                      color: aktif ? Colors.white70 : AppColors.teksAbu,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}