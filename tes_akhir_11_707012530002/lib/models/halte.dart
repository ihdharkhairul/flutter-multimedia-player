// Model data halte Koridor 1 Blok M - Kota
class Halte {
  final int urutan;
  final String nama;
  final String keterangan;
  final String pathAudio;

  const Halte({
    required this.urutan,
    required this.nama,
    required this.keterangan,
    required this.pathAudio,
  });
}

const List<Halte> daftarHalte = [
  Halte(
    urutan: 1,
    nama: 'Halte Blok M',
    keterangan: 'Bus Koridor 1 tujuan Kota akan segera tiba',
    pathAudio: 'audio/pengumuman_blok_m.mp3',
  ),
  Halte(
    urutan: 2,
    nama: 'Halte Bundaran HI',
    keterangan: 'Periksa kembali barang bawaan sebelum turun',
    pathAudio: 'audio/pengumuman_bundaran_hi.mp3',
  ),
  Halte(
    urutan: 3,
    nama: 'Halte Dukuh Atas',
    keterangan: 'Titik transit menuju LRT dan KRL',
    pathAudio: 'audio/pengumuman_dukuh_atas.mp3',
  ),
  Halte(
    urutan: 4,
    nama: 'Halte Monas',
    keterangan: 'Menuju Monumen Nasional dan Stasiun Kota',
    pathAudio: 'audio/pengumuman_monas.mp3',
  ),
];