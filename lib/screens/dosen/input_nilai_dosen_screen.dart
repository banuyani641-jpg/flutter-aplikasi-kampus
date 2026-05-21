import 'package:flutter/material.dart';
import '../../models/kelas_kuliah.dart';
import '../../models/nilai.dart';
import '../../service/akademik_service.dart';

class InputNilaiDosenScreen extends StatefulWidget {
  final String kodeProdi;

  const InputNilaiDosenScreen({super.key, required this.kodeProdi});

  @override
  State<InputNilaiDosenScreen> createState() => _InputNilaiDosenScreenState();
}

class _InputNilaiDosenScreenState extends State<InputNilaiDosenScreen> {
  KelasKuliah? kelasDipilih;

  // ── Tema warna ──
  static const Color bgDark = Color(0xFF07111F);
  static const Color bgCard = Color(0xFF0F1A2E);
  static const Color bgField = Color(0xFF131F33);
  static const Color primary = Color(0xFF6C63FF);
  static const Color teal = Color(0xFF00D4B1);
  static const Color gold = Color(0xFFFFB547);
  static const Color rose = Color(0xFFFF6B9D);

  String getNamaMK(String kodeMK) {
    final mk = AkademikService.listMK.firstWhere((m) => m.kode == kodeMK);
    return mk.nama;
  }

  String konversiHuruf(double nilai) {
    if (nilai >= 85) return 'A';
    if (nilai >= 75) return 'B';
    if (nilai >= 65) return 'C';
    if (nilai >= 50) return 'D';
    return 'E';
  }

  // Warna grade
  Color _gradeColor(String? huruf) {
    switch (huruf) {
      case 'A':
        return teal;
      case 'B':
        return const Color(0xFF4ADE80);
      case 'C':
        return gold;
      case 'D':
        return rose;
      case 'E':
        return const Color(0xFFFF4444);
      default:
        return Colors.white38;
    }
  }

  void inputNilai(Nilai nilai) {
    final angkaC = TextEditingController(
      text: nilai.nilaiAngka?.toString() ?? '',
    );

    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: gold.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.grade_rounded,
                      color: gold,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Input Nilai ${nilai.nim}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Nilai Angka',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.65),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: angkaC,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Contoh: 85',
                  hintStyle: TextStyle(
                    color: Colors.white.withValues(alpha: 0.28),
                    fontSize: 13,
                  ),
                  prefixIcon: Icon(
                    Icons.looks_one_rounded,
                    color: gold.withValues(alpha: 0.7),
                    size: 18,
                  ),
                  filled: true,
                  fillColor: bgField,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 13,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(13),
                    borderSide: BorderSide(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(13),
                    borderSide: BorderSide(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(13),
                    borderSide: const BorderSide(color: gold, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // Konversi grade hint
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _gradeHint('≥85', 'A', teal),
                    _gradeHint('≥75', 'B', const Color(0xFF4ADE80)),
                    _gradeHint('≥65', 'C', gold),
                    _gradeHint('≥50', 'D', rose),
                    _gradeHint('<50', 'E', const Color(0xFFFF4444)),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white54,
                        side: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        final angka = double.tryParse(angkaC.text);
                        if (angka == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text(
                                'Nilai harus angka',
                                style: TextStyle(color: Colors.white),
                              ),
                              backgroundColor: rose.withValues(alpha: 0.9),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          );
                          return;
                        }
                        setState(() {
                          nilai.nilaiAngka = angka;
                          nilai.nilaiHuruf = konversiHuruf(angka);
                        });
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: gold,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Simpan',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _gradeHint(String range, String grade, Color color) {
    return Column(
      children: [
        Text(
          grade,
          style: TextStyle(
            color: color,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          range,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.35), fontSize: 10),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final kelasDosen = AkademikService.listKelas
        .where((k) => k.kodeMatkul.startsWith(widget.kodeProdi))
        .toList();

    final nilaiKelas = kelasDipilih == null
        ? <Nilai>[]
        : AkademikService.listNilai
              .where((n) => n.idKelas == kelasDipilih!.id)
              .toList();

    return Scaffold(
      backgroundColor: bgDark,
      appBar: AppBar(
        backgroundColor: bgCard,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 16,
              color: Colors.white,
            ),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [gold, Color(0xFFFF9A3C)],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.grade_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'Input Nilai',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: Colors.white.withValues(alpha: 0.07)),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            // ── Dropdown Pilih Kelas ──
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: bgCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: kelasDipilih != null
                      ? primary.withValues(alpha: 0.4)
                      : Colors.white.withValues(alpha: 0.08),
                ),
              ),
              child: DropdownButtonFormField<KelasKuliah>(
                initialValue : kelasDipilih,
                dropdownColor: bgCard,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                icon: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: primary.withValues(alpha: 0.7),
                ),
                decoration: InputDecoration(
                  labelText: 'Pilih Kelas Kuliah',
                  labelStyle: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 13,
                  ),
                  border: InputBorder.none,
                  prefixIcon: Icon(
                    Icons.class_rounded,
                    color: primary.withValues(alpha: 0.6),
                    size: 18,
                  ),
                ),
                items: kelasDosen.map((kelas) {
                  return DropdownMenuItem(
                    value: kelas,
                    child: Text(
                      '${kelas.id} - ${getNamaMK(kelas.kodeMatkul)} - Kelas ${kelas.namaKelas}',
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    kelasDipilih = value;
                  });
                },
              ),
            ),

            const SizedBox(height: 16),

            // Info kelas terpilih
            if (kelasDipilih != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: primary.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: primary.withValues(alpha: 0.7),
                      size: 16,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${getNamaMK(kelasDipilih!.kodeMatkul)} · Kelas ${kelasDipilih!.namaKelas} · Semester ${kelasDipilih!.semester}',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: 12,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: teal.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: teal.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        '${nilaiKelas.length} Mhs',
                        style: const TextStyle(
                          color: teal,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],

            // ── Header list ──
            Row(
              children: [
                Container(
                  width: 4,
                  height: 18,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [gold, primary],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Daftar Nilai Mahasiswa',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ── List Nilai ──
            Expanded(
              child: kelasDipilih == null
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.touch_app_rounded,
                            color: Colors.white.withValues(alpha: 0.12),
                            size: 56,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Pilih kelas terlebih dahulu',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.35),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    )
                  : nilaiKelas.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.people_outline_rounded,
                            color: Colors.white.withValues(alpha: 0.12),
                            size: 56,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Belum ada mahasiswa di kelas ini',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.35),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: nilaiKelas.length,
                      itemBuilder: (context, index) {
                        final nilai = nilaiKelas[index];
                        final mahasiswa = AkademikService.listMahasiswa
                            .firstWhere((m) => m.nim == nilai.nim);
                        final sudahDiisi = nilai.nilaiAngka != null;
                        final gradeColor = _gradeColor(nilai.nilaiHuruf);

                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: bgCard,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: sudahDiisi
                                  ? gradeColor.withValues(alpha: 0.25)
                                  : Colors.white.withValues(alpha: 0.07),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 13,
                            ),
                            child: Row(
                              children: [
                                // Avatar inisial
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: primary.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: primary.withValues(alpha: 0.3),
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      mahasiswa.nama.isNotEmpty
                                          ? mahasiswa.nama[0].toUpperCase()
                                          : '?',
                                      style: const TextStyle(
                                        color: primary,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        mahasiswa.nama,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          _chip(
                                            mahasiswa.nim,
                                            Colors.white.withValues(alpha: 0.4),
                                          ),
                                          const SizedBox(width: 6),
                                          if (sudahDiisi) ...[
                                            _chip('${nilai.nilaiAngka}', gold),
                                            const SizedBox(width: 6),
                                            _chip(
                                              nilai.nilaiHuruf ?? '-',
                                              gradeColor,
                                            ),
                                          ] else
                                            _chip(
                                              'Belum dinilai',
                                              Colors.white.withValues(alpha: 0.3),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                // Tombol edit nilai
                                GestureDetector(
                                  onTap: () => inputNilai(nilai),
                                  child: Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: gold.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(11),
                                      border: Border.all(
                                        color: gold.withValues(alpha: 0.35),
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.edit_rounded,
                                      color: gold,
                                      size: 17,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}