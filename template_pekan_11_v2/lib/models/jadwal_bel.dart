// File: lib/models/jadwal_bel.dart

class JadwalBel {
  final String namaBel;
  final String waktu;
  final String pathAudio;

  // TODO 1: Lengkapi constructor dengan required parameter
  JadwalBel({
    required this.namaBel,
    required this.waktu,
    required this.pathAudio,
  });
}

// TODO 2: Isi daftarJadwalBel sesuai file audio di folder assets/audio/
List<JadwalBel> daftarJadwalBel = [
  JadwalBel(namaBel: 'Jam Istirahat Pertama', waktu: '09:30 WIB', pathAudio: 'audio/istirahat_pertama.mp3'),
  JadwalBel(namaBel: 'Jam Istirahat Kedua', waktu: '12:00 WIB', pathAudio: 'audio/istirahat_kedua.mp3'),
  JadwalBel(namaBel: 'Saatnya Pulang', waktu: '15:00 WIB', pathAudio: 'audio/saatnya_pulang.mp3'),
];
