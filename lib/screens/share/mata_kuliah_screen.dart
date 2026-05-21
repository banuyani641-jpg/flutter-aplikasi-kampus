import 'package:flutter/material.dart';
import '../../models/mata_kuliah.dart';
import '../../service/akademik_service.dart';

class MataKuliahScreen extends StatefulWidget {
  final String? kodeProdi;

  const MataKuliahScreen({super.key, this.kodeProdi});

  @override
  State<MataKuliahScreen> createState() => _MataKuliahScreenState();
}

class _MataKuliahScreenState extends State<MataKuliahScreen> {
  final kodeC = TextEditingController();
  final namaC = TextEditingController();
  final sksC = TextEditingController();
  final prodiC = TextEditingController();

  static const Color bgDark = Color(0xFF07111F);
  static const Color bgCard = Color(0xFF0F1A2E);
  static const Color bgField = Color(0xFF131F33);
  static const Color primary = Color(0xFF6C63FF);
  static const Color teal = Color(0xFF00D4B1);
  static const Color gold = Color(0xFFFFB547);
  static const Color rose = Color(0xFFFF6B9D);

  bool validasiMK({int? editIndex}) {
    final kode = kodeC.text.trim().toUpperCase();
    final nama = namaC.text.trim();
    final sks = int.tryParse(sksC.text.trim());
    final prodi = prodiC.text.trim().toUpperCase();
    final regexNama = RegExp(r'^[a-zA-Z\s]+$');

    if (kode.isEmpty || nama.isEmpty || sksC.text.isEmpty || prodi.isEmpty) {
      _snack('Semua data harus diisi', rose);
      return false;
    }
    if (kode.length > 10) {
      _snack('Kode mata kuliah maksimal 10 karakter', rose);
      return false;
    }
    final kodeSudahAda = AkademikService.listMK.asMap().entries.any(
      (entry) => entry.value.kode == kode && entry.key != editIndex,
    );
    if (kodeSudahAda) {
      _snack('Kode mata kuliah sudah terdaftar', rose);
      return false;
    }
    if (nama.length > 20) {
      _snack('Nama mata kuliah maksimal 20 karakter', rose);
      return false;
    }
    if (!regexNama.hasMatch(nama)) {
      _snack('Nama mata kuliah hanya boleh huruf dan spasi', rose);
      return false;
    }
    if (sks == null || sks < 1 || sks > 6) {
      _snack('SKS harus angka 1 sampai 6', rose);
      return false;
    }
    if (prodi != 'IK' && prodi != 'FIS' && prodi != 'BIO') {
      _snack('Kode prodi harus IK, FIS, atau BIO', rose);
      return false;
    }
    return true;
  }

  void _snack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(color: Colors.white)),
        backgroundColor: color.withValues(alpha: 0.9),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void clearForm() {
    kodeC.clear();
    namaC.clear();
    sksC.clear();
    prodiC.clear();
  }

  void tambah() {
    if (!validasiMK()) return;
    setState(() {
      AkademikService.listMK.add(
        MataKuliah(
          kode: kodeC.text.trim().toUpperCase(),
          nama: namaC.text.trim(),
          sks: int.parse(sksC.text.trim()),
          kodeProdi: prodiC.text.trim().toUpperCase(),
        ),
      );
    });
    clearForm();
    _snack('Mata kuliah berhasil ditambahkan', teal);
  }

  void hapus(int realIndex) {
    setState(() {
      AkademikService.listMK.removeAt(realIndex);
    });
    _snack('Mata kuliah berhasil dihapus', rose);
  }

  void edit(int realIndex) {
    final mk = AkademikService.listMK[realIndex];
    kodeC.text = mk.kode;
    namaC.text = mk.nama;
    sksC.text = mk.sks.toString();
    prodiC.text = mk.kodeProdi;

    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.edit_rounded,
                        color: primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Edit Mata Kuliah',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _buildField(
                  kodeC,
                  'Kode MK',
                  'Maksimal 10 karakter',
                  Icons.tag_rounded,
                  maxLength: 10,
                ),
                const SizedBox(height: 14),
                _buildField(
                  namaC,
                  'Nama MK',
                  'Hanya huruf dan spasi',
                  Icons.book_rounded,
                  maxLength: 20,
                ),
                const SizedBox(height: 14),
                _buildField(
                  sksC,
                  'SKS',
                  '1 sampai 6',
                  Icons.looks_one_rounded,
                  isNumber: true,
                ),
                const SizedBox(height: 14),
                _buildField(
                  prodiC,
                  'Kode Prodi',
                  'IK / FIS / BIO',
                  Icons.school_rounded,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          clearForm();
                          Navigator.pop(context);
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white54,
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.15),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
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
                          if (!validasiMK(editIndex: realIndex)) return;
                          setState(() {
                            AkademikService.listMK[realIndex] = MataKuliah(
                              kode: kodeC.text.trim().toUpperCase(),
                              nama: namaC.text.trim(),
                              sks: int.parse(sksC.text.trim()),
                              kodeProdi: prodiC.text.trim().toUpperCase(),
                            );
                          });
                          clearForm();
                          Navigator.pop(context);
                          _snack('Mata kuliah berhasil diubah', teal);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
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
      ),
    );
  }

  Widget _buildField(
    TextEditingController c,
    String label,
    String hint,
    IconData icon, {
    int? maxLength,
    bool isNumber = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.7),
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: c,
          maxLength: maxLength,
          keyboardType: isNumber ? TextInputType.number : TextInputType.text,
          style: const TextStyle(color: Colors.white, fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: Colors.white.withValues(alpha: 0.3),
              fontSize: 13,
            ),
            prefixIcon: Icon(
              icon,
              color: primary.withValues(alpha: 0.7),
              size: 18,
            ),
            counterText: '',
            filled: true,
            fillColor: bgField,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: primary, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  Color _prodiColor(String kodeProdi) {
    if (kodeProdi == 'IK') return teal;
    if (kodeProdi == 'FIS') return gold;
    if (kodeProdi == 'BIO') return const Color(0xFF4ADE80);
    return primary;
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.kodeProdi == null
        ? AkademikService.listMK
        : AkademikService.listMK
              .where((mk) => mk.kodeProdi == widget.kodeProdi)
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
                  colors: [primary, Color(0xFF8B5CF6)],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'Manajemen Mata Kuliah',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: Colors.white.withValues(alpha: 0.07),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: bgCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 4,
                        height: 18,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [primary, teal],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Tambah Mata Kuliah',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _buildField(
                    kodeC,
                    'Kode MK',
                    'Maksimal 10 karakter',
                    Icons.tag_rounded,
                    maxLength: 10,
                  ),
                  const SizedBox(height: 14),
                  _buildField(
                    namaC,
                    'Nama MK',
                    'Hanya huruf dan spasi',
                    Icons.book_rounded,
                    maxLength: 20,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _buildField(
                          sksC,
                          'SKS',
                          '1 - 6',
                          Icons.looks_one_rounded,
                          isNumber: true,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildField(
                          prodiC,
                          'Kode Prodi',
                          'IK / FIS / BIO',
                          Icons.school_rounded,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: tambah,
                      icon: const Icon(Icons.add_rounded, size: 20),
                      label: const Text(
                        'Tambah Mata Kuliah',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                Container(
                  width: 4,
                  height: 18,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [teal, primary],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Daftar Mata Kuliah',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: teal.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: teal.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    '${data.length} MK',
                    style: const TextStyle(
                      color: teal,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Expanded(
              child: data.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.menu_book_rounded,
                            color: Colors.white.withValues(alpha: 0.15),
                            size: 56,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Belum ada mata kuliah',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.35),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: data.length,
                      itemBuilder: (_, i) {
                        final mk = data[i];
                        final realIndex = AkademikService.listMK.indexOf(mk);
                        final accentColor = _prodiColor(mk.kodeProdi);

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: bgCard,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: accentColor.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 46,
                                  height: 46,
                                  decoration: BoxDecoration(
                                    color: accentColor.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: accentColor.withValues(alpha: 0.3),
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      mk.kode.length > 4
                                          ? mk.kode.substring(0, 4)
                                          : mk.kode,
                                      style: TextStyle(
                                        color: accentColor,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        mk.nama,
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
                                            mk.kode,
                                            Colors.white.withValues(
                                              alpha: 0.45,
                                            ),
                                          ),

                                          const SizedBox(width: 6),
                                          _chip('SKS ${mk.sks}', gold),
                                          const SizedBox(width: 6),
                                          _chip(mk.kodeProdi, accentColor),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _actionBtn(
                                  icon: Icons.edit_rounded,
                                  color: primary,
                                  onTap: () => edit(realIndex),
                                ),
                                const SizedBox(width: 8),
                                _actionBtn(
                                  icon: Icons.delete_rounded,
                                  color: rose,
                                  onTap: () => hapus(realIndex),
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

  Widget _actionBtn({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Icon(icon, color: color, size: 16),
      ),
    );
  }
}
