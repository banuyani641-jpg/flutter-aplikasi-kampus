import 'package:flutter/material.dart';
import '../../service/akademik_service.dart';
import '../../models/dosen.dart';

class AdminDosenScreen extends StatefulWidget {
  const AdminDosenScreen({super.key});

  @override
  State<AdminDosenScreen> createState() => _AdminDosenScreenState();
}

class _AdminDosenScreenState extends State<AdminDosenScreen> {
  final nidnC  = TextEditingController();
  final namaC  = TextEditingController();
  final prodiC = TextEditingController();

  static const Color _bg       = Color(0xFF0D1B2A);
  static const Color _surface  = Color(0xFF112240);
  static const Color _card     = Color(0xFF1A2F4A);
  static const Color _border   = Color(0xFF1E3A5F);
  static const Color _accent   = Color(0xFF2196F3);
  static const Color _cyan     = Color(0xFF00BCD4);
  static const Color _textPrim = Color(0xFFE8F4FD);
  static const Color _textSec  = Color(0xFF90A4AE);
  static const Color _danger   = Color(0xFFEF5350);

  
  bool validasi({int? editIndex}) {
    final nidn  = nidnC.text.trim();
    final nama  = namaC.text.trim();
    final prodi = prodiC.text.trim().toUpperCase();
    final regexNama = RegExp(r'^[a-zA-Z\s.]+$');

    if (nidn.isEmpty || nama.isEmpty || prodi.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua data harus diisi')),
      );
      return false;
    }
    if (nidn.length != 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('NIDN harus 4 digit')),
      );
      return false;
    }
    final nidnSudahAda = AkademikService.listDosen.asMap().entries.any(
      (entry) => entry.value.nidn == nidn && entry.key != editIndex,
    );
    if (nidnSudahAda) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('NIDN sudah terdaftar')),
      );
      return false;
    }
    if (!regexNama.hasMatch(nama)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama dosen tidak boleh angka atau simbol')),
      );
      return false;
    }
    if (nama.replaceAll(' ', '').length < 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama minimal 5 huruf')),
      );
      return false;
    }
    if (prodi != 'IK' && prodi != 'FIS' && prodi != 'BIO') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kode prodi harus IK, FIS, atau BIO')),
      );
      return false;
    }
    return true;
  }

  void clearForm() {
    nidnC.clear();
    namaC.clear();
    prodiC.clear();
  }

  void tambah() {
    if (!validasi()) return;
    setState(() {
      AkademikService.listDosen.add(
        Dosen(
          nidn: nidnC.text.trim(),
          nama: namaC.text.trim(),
          kodeProdi: prodiC.text.trim().toUpperCase(),
        ),
      );
    });
    clearForm();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Dosen berhasil ditambahkan')),
    );
  }

  void editDosen(int index) {
    final d = AkademikService.listDosen[index];
    nidnC.text  = d.nidn;
    namaC.text  = d.nama;
    prodiC.text = d.kodeProdi;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: _border),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _accent.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.edit_rounded, color: _accent, size: 20),
            ),
            const SizedBox(width: 12),
            const Text('Edit Dosen',
                style: TextStyle(
                    color: _textPrim,
                    fontSize: 17,
                    fontWeight: FontWeight.w600)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _dialogField(nidnC, 'NIDN', Icons.badge_rounded,
                keyboardType: TextInputType.number, maxLength: 4),
            const SizedBox(height: 12),
            _dialogField(namaC, 'Nama Dosen', Icons.person_rounded),
            const SizedBox(height: 12),
            _dialogField(prodiC, 'Kode Prodi IK/FIS/BIO', Icons.school_rounded),
          ],
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          TextButton(
            onPressed: () { clearForm(); Navigator.pop(context); },
            style: TextButton.styleFrom(foregroundColor: _textSec),
            child: const Text('Batal'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              if (!validasi(editIndex: index)) return;
              setState(() {
                AkademikService.listDosen[index] = Dosen(
                  nidn: nidnC.text.trim(),
                  nama: namaC.text.trim(),
                  kodeProdi: prodiC.text.trim().toUpperCase(),
                );
              });
              clearForm();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _accent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            icon: const Icon(Icons.save_rounded, size: 16),
            label: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void hapus(int index) {
    setState(() => AkademikService.listDosen.removeAt(index));
  }

  //  HELPER WIDGET

  Color _prodiColor(String kode) {
    switch (kode) {
      case 'IK':  return _accent;
      case 'FIS': return _cyan;
      case 'BIO': return const Color(0xFF4CAF50);
      default:    return const Color(0xFF9C27B0);
    }
  }

  String _initials(String nama) {
    final parts = nama.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return nama.isNotEmpty ? nama[0].toUpperCase() : '?';
  }

  InputDecoration _inputDeco(String label, IconData icon, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: const TextStyle(color: _textSec, fontSize: 13),
      hintStyle: TextStyle(color: _textSec.withValues(alpha: 0.5), fontSize: 13),
      prefixIcon: Icon(icon, color: _accent, size: 18),
      counterText: '',
      filled: true,
      fillColor: _card,
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _border)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _border)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _accent, width: 1.5)),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    );
  }

  Widget _dialogField(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    TextInputType? keyboardType,
    int? maxLength,
  }) {
    return TextField(
      controller: ctrl,
      keyboardType: keyboardType,
      maxLength: maxLength,
      style: const TextStyle(color: _textPrim),
      decoration: _inputDeco(label, icon),
    );
  }

  Widget _badge(String text, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withValues(alpha: 0.25), width: 0.5),
        ),
        child: Text(text,
            style: TextStyle(
                color: color, fontSize: 11, fontWeight: FontWeight.w500)),
      );

  Widget _iconBtn(IconData icon, Color color, VoidCallback onTap) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withValues(alpha: 0.25), width: 0.5),
          ),
          child: Icon(icon, color: color, size: 16),
        ),
      );

  Widget _sectionLabel(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text,
            style: const TextStyle(
                color: _textSec,
                fontSize: 11,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.5)),
      );

  
  //  BUILD

  @override
  Widget build(BuildContext context) {
    final list = AkademikService.listDosen;

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: _textPrim, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Manajemen Dosen',
                style: TextStyle(
                    color: _textPrim,
                    fontSize: 16,
                    fontWeight: FontWeight.w600)),
            Text('Universitas Nusa Cendana',
                style: TextStyle(color: _textSec, fontSize: 11)),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: _border, height: 1),
        ),
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // ── PANEL KIRI: FORM 
          Container(
            width: 300,
            height: double.infinity,
            decoration: const BoxDecoration(
              color: _surface,
              border: Border(right: BorderSide(color: _border)),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _accent.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.person_add_rounded,
                            color: _accent, size: 20),
                      ),
                      const SizedBox(width: 10),
                      const Text('Tambah Dosen',
                          style: TextStyle(
                              color: _textPrim,
                              fontSize: 15,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 20),

                  _sectionLabel('NIDN'),
                  TextField(
                    controller: nidnC,
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    style: const TextStyle(color: _textPrim, fontSize: 14),
                    decoration: _inputDeco('NIDN 4 digit', Icons.badge_rounded,
                        hint: 'Contoh: 1234'),
                  ),
                  const SizedBox(height: 14),

                  _sectionLabel('NAMA DOSEN'),
                  TextField(
                    controller: namaC,
                    style: const TextStyle(color: _textPrim, fontSize: 14),
                    decoration: _inputDeco(
                        'Nama Dosen', Icons.person_rounded,
                        hint: 'Contoh: Dr. Budi Santoso'),
                  ),
                  const SizedBox(height: 14),

                  _sectionLabel('KODE PRODI'),
                  TextField(
                    controller: prodiC,
                    style: const TextStyle(color: _textPrim, fontSize: 14),
                    decoration: _inputDeco(
                        'Kode Prodi IK/FIS/BIO', Icons.school_rounded,
                        hint: 'IK / FIS / BIO'),
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: tambah,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _accent,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Tambah Dosen',
                          style: TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 14)),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── PANEL KANAN: DAFTAR ───────────────────────────────────────
          Expanded(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24, vertical: 14),
                  decoration: const BoxDecoration(
                    color: _surface,
                    border: Border(bottom: BorderSide(color: _border)),
                  ),
                  child: Row(
                    children: [
                      const Text('Daftar Dosen',
                          style: TextStyle(
                              color: _textPrim,
                              fontSize: 17,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: _accent.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: _accent.withValues(alpha: 0.3), width: 0.5),
                        ),
                        child: Text('${list.length} Dosen',
                            style: const TextStyle(
                                color: _accent,
                                fontSize: 12,
                                fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: list.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.people_outline_rounded,
                                  size: 56,
                                  color: _textSec.withValues(alpha: 0.4)),
                              const SizedBox(height: 12),
                              const Text('Belum ada data dosen',
                                  style: TextStyle(
                                      color: _textSec, fontSize: 14)),
                            ],
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(20),
                          itemCount: list.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, i) {
                            final d  = list[i];
                            final pc = _prodiColor(d.kodeProdi);

                            return Container(
                              decoration: BoxDecoration(
                                color: _card,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: _border, width: 0.5),
                              ),
                              child: ListTile(
                                contentPadding:
                                    const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 8),
                                leading: Container(
                                  width: 46,
                                  height: 46,
                                  decoration: BoxDecoration(
                                   color: _accent.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                        color:_accent.withValues(alpha: 0.35) ,
                                        width: 0.5),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(_initials(d.nama),
                                      style: TextStyle(
                                          color: pc,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700)),
                                ),
                                title: Text(d.nama,
                                    style: const TextStyle(
                                        color: _textPrim,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600)),
                                subtitle: Padding(
                                  padding: const EdgeInsets.only(top: 5),
                                  child: Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: [
                                      _badge('NIDN: ${d.nidn}', _textSec),
                                      _badge(d.kodeProdi, pc),
                                    ],
                                  ),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _iconBtn(Icons.edit_rounded, _accent,
                                        () => editDosen(i)),
                                    const SizedBox(width: 6),
                                    _iconBtn(Icons.delete_rounded, _danger,
                                        () => hapus(i)),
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
        ],
      ),
    );
  }
}