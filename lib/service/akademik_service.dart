import '../models/dosen.dart';
import '../models/mahasiswa.dart';
import '../models/mata_kuliah.dart';
import '../models/kelas_kuliah.dart';
import '../models/nilai.dart';

class AkademikService {
  static List<Dosen> listDosen = [
    Dosen(nidn: 'D001', nama: 'Dr. Rina sari meidan', kodeProdi: 'IK'),
    Dosen(nidn: 'D004', nama: 'Dr. Andi Santosep', kodeProdi: 'IK'),
    Dosen(nidn: 'D002', nama: 'Dr. Budi Purnama', kodeProdi: 'FIS'),
    Dosen(nidn: 'D005', nama: 'Dr. Sari Bunga', kodeProdi: 'FIS'),
    Dosen(nidn: 'D003', nama: 'Dr. Citra Linaya', kodeProdi: 'BIO'),
    Dosen(nidn: 'D006', nama: 'Dr. Lina Cantika', kodeProdi: 'BIO'),
  ];

  static List<Mahasiswa> listMahasiswa = [
    Mahasiswa(nim: '2406080090', nama: 'Andi Saputra Wijaya', jenisKelamin: 'L', kodeProdi: 'IK', angkatan: '2024', nidnDosenPembimbing: 'D001'),
    Mahasiswa(nim: '2406080091', nama: 'Budi Santoso Pratama', jenisKelamin: 'L', kodeProdi: 'IK', angkatan: '2024', nidnDosenPembimbing: 'D001'),
    Mahasiswa(nim: '2406080092', nama: 'Citra Lestari Anggraini', jenisKelamin: 'P', kodeProdi: 'IK', angkatan: '2024', nidnDosenPembimbing: 'D004'),
    Mahasiswa(nim: '2306080093', nama: 'Dewi Kartika Sari', jenisKelamin: 'P', kodeProdi: 'IK', angkatan: '2023', nidnDosenPembimbing: 'D004'),
    Mahasiswa(nim: '2306080094', nama: 'Eko Prasetyo Nugroho', jenisKelamin: 'L', kodeProdi: 'IK', angkatan: '2023', nidnDosenPembimbing: 'D001'),
    Mahasiswa(nim: '2206080095', nama: 'Fajar Ramadhan Putra', jenisKelamin: 'L', kodeProdi: 'IK', angkatan: '2022', nidnDosenPembimbing: 'D004'),

    Mahasiswa(nim: '2402090090', nama: 'Gilang Mahendra Kusuma', jenisKelamin: 'L', kodeProdi: 'FIS', angkatan: '2024', nidnDosenPembimbing: 'D002'),
    Mahasiswa(nim: '2402090091', nama: 'Hana Putri Aisyah', jenisKelamin: 'P', kodeProdi: 'FIS', angkatan: '2024', nidnDosenPembimbing: 'D005'),
    Mahasiswa(nim: '2302090092', nama: 'Irfan Hidayatullah', jenisKelamin: 'L', kodeProdi: 'FIS', angkatan: '2023', nidnDosenPembimbing: 'D002'),
    Mahasiswa(nim: '2302090093', nama: 'Jeni Permata Sari', jenisKelamin: 'P', kodeProdi: 'FIS', angkatan: '2023', nidnDosenPembimbing: 'D005'),

    Mahasiswa(nim: '2403090090', nama: 'Kiki Amelia Putri', jenisKelamin: 'P', kodeProdi: 'BIO', angkatan: '2024', nidnDosenPembimbing: 'D003'),
    Mahasiswa(nim: '2403090091', nama: 'Lukman Hakim Pratama', jenisKelamin: 'L', kodeProdi: 'BIO', angkatan: '2024', nidnDosenPembimbing: 'D006'),
    Mahasiswa(nim: '2303090092', nama: 'Maya Sari Dewi', jenisKelamin: 'P', kodeProdi: 'BIO', angkatan: '2023', nidnDosenPembimbing: 'D003'),
    Mahasiswa(nim: '2303090093', nama: 'Nando Pratama Saputra', jenisKelamin: 'L', kodeProdi: 'BIO', angkatan: '2023', nidnDosenPembimbing: 'D006'),
  ];

  static List<MataKuliah> listMK = [
    MataKuliah(kode: 'IK101', nama: 'Algoritma', sks: 3, kodeProdi: 'IK'),
    MataKuliah(kode: 'IK102', nama: 'Struktur Data', sks: 3, kodeProdi: 'IK'),
    MataKuliah(kode: 'IK103', nama: 'Basis Data', sks: 3, kodeProdi: 'IK'),
    MataKuliah(kode: 'FIS101', nama: 'Fisika Dasar', sks: 3, kodeProdi: 'FIS'),
    MataKuliah(kode: 'FIS102', nama: 'Mekanika', sks: 3, kodeProdi: 'FIS'),
    MataKuliah(kode: 'BIO101', nama: 'Biologi Umum', sks: 3, kodeProdi: 'BIO'),
    MataKuliah(kode: 'BIO102', nama: 'Genetika', sks: 3, kodeProdi: 'BIO'),
  ];

  static List<KelasKuliah> listKelas = [
    KelasKuliah(id: 'KIK1', semester: '20241', kodeMatkul: 'IK101', nidnDosen: 'D001', namaKelas: 'A', kapasitas: 30, jumlahPeserta: 0),
    KelasKuliah(id: 'KIK2', semester: '20241', kodeMatkul: 'IK102', nidnDosen: 'D004', namaKelas: 'B', kapasitas: 25, jumlahPeserta: 0),
    KelasKuliah(id: 'KIK3', semester: '20241', kodeMatkul: 'IK103', nidnDosen: 'D001', namaKelas: 'C', kapasitas: 30, jumlahPeserta: 0),
    KelasKuliah(id: 'KFIS1', semester: '20241', kodeMatkul: 'FIS101', nidnDosen: 'D002', namaKelas: 'A', kapasitas: 25, jumlahPeserta: 0),
    KelasKuliah(id: 'KFIS2', semester: '20241', kodeMatkul: 'FIS102', nidnDosen: 'D005', namaKelas: 'B', kapasitas: 25, jumlahPeserta: 0),
    KelasKuliah(id: 'KBIO1', semester: '20241', kodeMatkul: 'BIO101', nidnDosen: 'D003', namaKelas: 'A', kapasitas: 20, jumlahPeserta: 0),
    KelasKuliah(id: 'KBIO2', semester: '20241', kodeMatkul: 'BIO102', nidnDosen: 'D006', namaKelas: 'B', kapasitas: 20, jumlahPeserta: 0),
  ];

  static List<Map<String, dynamic>> listKrs = [];

  static List<Nilai> listNilai = [];
}