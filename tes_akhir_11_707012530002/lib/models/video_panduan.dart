// Model data video panduan penumpang
class VideoPanduan {
  final String judul;
  final String keterangan;
  final String sumber;
  final bool isStreaming;

  const VideoPanduan({
    required this.judul,
    required this.keterangan,
    required this.sumber,
    required this.isStreaming,
  });
}

const List<VideoPanduan> daftarVideo = [
  VideoPanduan(
    judul: 'Mars Telkom University',
    keterangan: 'Video lokal dari folder assets/video',
    sumber: 'assets/video/mars_telkom_university.mp4',
    isStreaming: false,
  ),
  VideoPanduan(
    judul: 'Kondisi Jalur Koridor 1',
    keterangan: 'Pantauan terkini jalur Blok M - Kota',
    sumber: 'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
    isStreaming: true,
  ),
];