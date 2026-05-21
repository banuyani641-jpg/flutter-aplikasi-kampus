import 'package:flutter/material.dart';
import '../../models/kelas_kuliah.dart';
import '../../service/akademik_service.dart';

class KelasKuliahScreen extends StatefulWidget {
  final String? kodeProdi;

  const KelasKuliahScreen({
    super.key,
    this.kodeProdi,
  });

  @override
  State<KelasKuliahScreen> createState() => _KelasKuliahScreenState();
}

class _KelasKuliahScreenState extends State<KelasKuliahScreen> {
  final idC        = TextEditingController();
  final semesterC  = TextEditingController(text: '20241');
  final mkC        = TextEditingController();
  final dosenC     = TextEditingController();
  final namaKelasC = TextEditingController();
  final kapasitasC = TextEditingController();

  static const Color bgDark  = Color(0xFF07111F);
  static const Color bgCard  = Color(0xFF0F1A2E);
  static const Color bgField = Color(0xFF131F33);
  static const Color primary = Color(0xFF6C63FF);
  static const Color teal    = Color(0xFF00D4B1);
  static const Color gold    = Color(0xFFFFB547);
  static const Color rose    = Color(0xFFFF6B9D);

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

  void tambah() {
    if (idC.text.isEmpty ||
        semesterC.text.isEmpty ||
        mkC.text.isEmpty ||
        dosenC.text.isEmpty ||
        namaKelasC.text.isEmpty ||
        kapasitasC.text.isEmpty) {
      _snack('Semua data harus diisi', rose);
      return;
    }

    setState(() {
      AkademikService.listKelas.add(
        KelasKuliah(
          id: idC.text,
          semester: semesterC.text,
          kodeMatkul: mkC.text,
          nidnDosen: dosenC.text,
          namaKelas: namaKelasC.text,
          kapasitas: int.tryParse(kapasitasC.text) ?? 0,
          jumlahPeserta: 0,
        ),
      );
    });

    idC.clear();
    semesterC.text = '20241';
    mkC.clear();
    dosenC.clear();
    namaKelasC.clear();
    kapasitasC.clear();
    _snack('Kelas berhasil ditambahkan', teal);
  }

  void hapus(int realIndex) {
    setState(() {
      AkademikService.listKelas.removeAt(realIndex);
    });
    _snack('Kelas berhasil dihapus', rose);
  }

  void edit(int realIndex) {
    final kelas = AkademikService.listKelas[realIndex];

    idC.text        = kelas.id;
    semesterC.text  = kelas.semester;
    mkC.text        = kelas.kodeMatkul;
    dosenC.text     = kelas.nidnDosen;
    namaKelasC.text = kelas.namaKelas;
    kapasitasC.text = kelas.kapasitas.toString();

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
                        color: rose.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.class_rounded, color: rose, size: 20),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Edit Kelas Kuliah',
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                _buildField(idC,        'ID Kelas',          'Contoh: KLS001',   Icons.tag_rounded),
                const SizedBox(height: 12),
                _buildField(semesterC,  'Semester',          'Contoh: 20241',    Icons.calendar_today_rounded),
                const SizedBox(height: 12),
                _buildField(mkC,        'Kode Mata Kuliah',  'Contoh: IK101',    Icons.menu_book_rounded),
                const SizedBox(height: 12),
                _buildField(dosenC,     'NIDN Dosen',        'Nomor NIDN',       Icons.person_rounded),
                const SizedBox(height: 12),
                _buildField(namaKelasC, 'Nama Kelas',        'Contoh: A / B',    Icons.door_front_door_rounded),
                const SizedBox(height: 12),
                _buildField(kapasitasC, 'Kapasitas',         'Jumlah maks',      Icons.people_rounded, isNumber: true),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () { clearForm(); Navigator.pop(context); },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white54,
                          side: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: const Text('Batal'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            AkademikService.listKelas[realIndex] = KelasKuliah(
                              id: idC.text,
                              semester: semesterC.text,
                              kodeMatkul: mkC.text,
                              nidnDosen: dosenC.text,
                              namaKelas: namaKelasC.text,
                              kapasitas: int.tryParse(kapasitasC.text) ?? 0,
                              jumlahPeserta: kelas.jumlahPeserta,
                            );
                          });
                          clearForm();
                          Navigator.pop(context);
                          _snack('Kelas berhasil diubah', teal);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 0,
                        ),
                        child: const Text('Simpan', style: TextStyle(fontWeight: FontWeight.w700)),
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

  void clearForm() {
    idC.clear();
    semesterC.text = '20241';
    mkC.clear();
    dosenC.clear();
    namaKelasC.clear();
    kapasitasC.clear();
  }

  Widget _buildField(
    TextEditingController c,
    String label,
    String hint,
    IconData icon, {
    bool isNumber = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.65),
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: c,
          keyboardType: isNumber ? TextInputType.number : TextInputType.text,
          style: const TextStyle(color: Colors.white, fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.28), fontSize: 13),
            prefixIcon: Icon(icon, color: primary.withValues(alpha: 0.7), size: 18),
            filled: true,
            fillColor: bgField,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: primary, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget _pesertaBar(int peserta, int kapasitas) {
    final pct = kapasitas > 0 ? (peserta / kapasitas).clamp(0.0, 1.0) : 0.0;
    final Color barColor = pct >= 0.9 ? rose : pct >= 0.6 ? gold : teal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Peserta', style: TextStyle(color: Colors.white.withValues(alpha: 0.45), fontSize: 10)),
            Text(
              '$peserta / $kapasitas',
              style: TextStyle(color: barColor, fontSize: 10, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 4,
            backgroundColor: Colors.white.withValues(alpha: 0.08),
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
          ),
        ),
      ],
    );
  }

  Widget _chip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600)),
    );
  }

  Widget _actionBtn({required IconData icon, required Color color, required VoidCallback onTap}) {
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

  @override
  Widget build(BuildContext context) {
    final data = widget.kodeProdi == null
        ? AkademikService.listKelas
        : AkademikService.listKelas
            .where((k) => k.kodeMatkul.startsWith(widget.kodeProdi!))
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
            child: const Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: Colors.white),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [rose, Color(0xFFFF9A7A)]),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.class_rounded, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 12),
            const Text(
              'Manajemen Kelas Kuliah',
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
                        width: 4, height: 18,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [rose, primary],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Tambah Kelas Kuliah',
                        style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _buildField(idC,       'ID Kelas',   'Contoh: KLS001', Icons.tag_rounded)),
                      const SizedBox(width: 12),
                      Expanded(child: _buildField(semesterC, 'Semester',   'Contoh: 20241',  Icons.calendar_today_rounded)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _buildField(mkC,    'Kode MK',    'Contoh: IK101', Icons.menu_book_rounded)),
                      const SizedBox(width: 12),
                      Expanded(child: _buildField(dosenC, 'NIDN Dosen', 'Nomor NIDN',   Icons.person_rounded)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _buildField(namaKelasC, 'Nama Kelas', 'Contoh: A / B', Icons.door_front_door_rounded)),
                      const SizedBox(width: 12),
                      Expanded(child: _buildField(kapasitasC, 'Kapasitas',  'Jumlah maks',  Icons.people_rounded, isNumber: true)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: tambah,
                      icon: const Icon(Icons.add_rounded, size: 20),
                      label: const Text(
                        'Tambah Kelas',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: rose,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            Row(
              children: [
                Container(
                  width: 4, height: 18,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [teal, rose],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Daftar Kelas Kuliah',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: rose.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: rose.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    '${data.length} Kelas',
                    style: const TextStyle(color: rose, fontSize: 11, fontWeight: FontWeight.w700),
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
                          Icon(Icons.class_rounded, color: Colors.white.withValues(alpha: 0.12), size: 56),
                          const SizedBox(height: 14),
                          Text(
                            'Belum ada kelas kuliah',
                            style: TextStyle(color: Colors.white.withValues(alpha: 0.35), fontSize: 14),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: data.length,
                      itemBuilder: (context, index) {
                        final k = data[index];
                        final realIndex = AkademikService.listKelas.indexOf(k);

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: bgCard,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: rose.withValues(alpha: 0.18)),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 46,
                                      height: 46,
                                      decoration: BoxDecoration(
                                        color: rose.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: rose.withValues(alpha: 0.3)),
                                      ),
                                      child: Center(
                                        child: Text(
                                          k.namaKelas.length > 2 ? k.namaKelas.substring(0, 2) : k.namaKelas,
                                          style: const TextStyle(
                                            color: rose,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${k.kodeMatkul} — Kelas ${k.namaKelas}',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          const SizedBox(height: 5),
                                          Wrap(
                                            spacing: 5,
                                            runSpacing: 4,
                                            children: [
                                              _chip('ID: ${k.id}', Colors.white.withValues(alpha: 0.4)),
                                              _chip('Sem ${k.semester}', gold),
                                              _chip('NIDN ${k.nidnDosen}', teal),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    _actionBtn(icon: Icons.edit_rounded,   color: primary, onTap: () => edit(realIndex)),
                                    const SizedBox(width: 6),
                                    _actionBtn(icon: Icons.delete_rounded, color: rose,    onTap: () => hapus(realIndex)),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                _pesertaBar(k.jumlahPeserta, k.kapasitas),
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
}