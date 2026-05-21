import 'akademik_service.dart';

class AuthService {
  static Map<String, String>? login(String username, String password) {
    if (password != '123') return null;

    // ADMIN UNIVERSITAS
    if (username == 'adminuniv') {
      return {'role': 'admin_univ'};
    }

    // ADMIN PRODI
    if (username == 'ilkom') {
      return {'role': 'admin_prodi', 'kodeProdi': 'IK'};
    }

    if (username == 'fisika') {
      return {'role': 'admin_prodi', 'kodeProdi': 'FIS'};
    }

    if (username == 'bio') {
      return {'role': 'admin_prodi', 'kodeProdi': 'BIO'};
    }

    // DOSEN LOGIN PAKAI NIDN
    for (final dosen in AkademikService.listDosen) {
      if (username == dosen.nidn) {
        return {
          'role': 'dosen',
          'kodeProdi': dosen.kodeProdi,
          'nidn': dosen.nidn,
          'nama': dosen.nama,
        };
      }
    }

    // MAHASISWA LOGIN PAKAI NIM
    for (final mhs in AkademikService.listMahasiswa) {
      if (username == mhs.nim) {
        return {
          'role': 'mahasiswa',
          'kodeProdi': mhs.kodeProdi,
          'nim': mhs.nim,
          'nama': mhs.nama,
        };
      }
    }

    return null;
  }
}
