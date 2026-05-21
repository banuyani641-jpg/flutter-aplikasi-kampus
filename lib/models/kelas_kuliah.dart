class KelasKuliah {
  String id;
  String semester;
  String kodeMatkul;
  String nidnDosen;
  String namaKelas;
  int kapasitas;
  int jumlahPeserta;

  KelasKuliah({
    required this.id,
    required this.semester,
    required this.kodeMatkul,
    required this.nidnDosen,
    required this.namaKelas,
    required this.kapasitas,
    required this.jumlahPeserta,
  });
}