import 'package:flutter/material.dart';
import '../../models/mahasiswa.dart';
import '../../service/akademik_service.dart';

class MahasiswaScreen extends StatefulWidget {
  final String? kodeProdi;
  final bool readOnly;

  const MahasiswaScreen({
    super.key,
    this.kodeProdi,
    this.readOnly = false,
  });

  @override
  State<MahasiswaScreen> createState() => _MahasiswaScreenState();
}

class _MahasiswaScreenState extends State<MahasiswaScreen> {
  final nimController = TextEditingController();
  final namaController = TextEditingController();
  final prodiController = TextEditingController();
  final angkatanController = TextEditingController();
  final nidnDosenController = TextEditingController();

  String jenisKelamin = 'Laki-laki';

  static const Color _bg = Color(0xFF0D1B2A);
  static const Color _surface = Color(0xFF112240);
  static const Color _card = Color(0xFF1A2F4A);
  static const Color _border = Color(0xFF1E3A5F);
  static const Color _accent = Color(0xFF2196F3);
  static const Color _cyan = Color(0xFF00BCD4);
  static const Color _textPrim = Color(0xFFE8F4FD);
  static const Color _textSec = Color(0xFF90A4AE);
  static const Color _danger = Color(0xFFEF5350);

  bool validasiInput({int? editIndex}) {
    final nim = nimController.text.trim();
    final nama = namaController.text.trim();
    final prodi = prodiController.text.trim().toUpperCase();
    final angkatan = int.tryParse(angkatanController.text.trim());
    final nidnDosen = nidnDosenController.text.trim();
    final regexNama = RegExp(r'^[a-zA-Z\s]+$');

    if (nim.length != 10 || int.tryParse(nim) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('NIM harus 10 digit angka')),
      );
      return false;
    }

    final nimSudahAda = AkademikService.listMahasiswa.asMap().entries.any(
          (entry) => entry.value.nim == nim && entry.key != editIndex,
        );

    if (nimSudahAda) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('NIM sudah terdaftar')),
      );
      return false;
    }

    if (nama.length < 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama minimal 5 karakter')),
      );
      return false;
    }

    if (!regexNama.hasMatch(nama)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama hanya boleh huruf dan spasi')),
      );
      return false;
    }

    if (prodi != 'IK' && prodi != 'FIS' && prodi != 'BIO') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kode prodi harus IK, FIS, atau BIO')),
      );
      return false;
    }

    if (angkatan == null || angkatan < 2018 || angkatan > 2026) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Angkatan harus 2018 - 2026')),
      );
      return false;
    }

    final dosenAda = AkademikService.listDosen.any(
      (dosen) => dosen.nidn == nidnDosen,
    );

    if (!dosenAda) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('NIDN dosen pembimbing tidak ditemukan')),
      );
      return false;
    }

    return true;
  }

  void tambahMahasiswa() {
    if (!validasiInput()) return;

    setState(() {
      AkademikService.listMahasiswa.add(
        Mahasiswa(
          nim: nimController.text.trim(),
          nama: namaController.text.trim(),
          jenisKelamin: jenisKelamin,
          kodeProdi: prodiController.text.trim().toUpperCase(),
          angkatan: angkatanController.text.trim(),
          nidnDosenPembimbing: nidnDosenController.text.trim(),
        ),
      );
    });

    clearForm();
  }

  void clearForm() {
    nimController.clear();
    namaController.clear();
    prodiController.clear();
    angkatanController.clear();
    nidnDosenController.clear();
    setState(() => jenisKelamin = 'Laki-laki');
  }

  void hapusMahasiswa(int realIndex) {
    setState(() => AkademikService.listMahasiswa.removeAt(realIndex));
  }

  void editMahasiswa(int realIndex) {
    final mhs = AkademikService.listMahasiswa[realIndex];

    nimController.text = mhs.nim;
    namaController.text = mhs.nama;
    prodiController.text = mhs.kodeProdi;
    angkatanController.text = mhs.angkatan;
    nidnDosenController.text = mhs.nidnDosenPembimbing;
    jenisKelamin = mhs.jenisKelamin;

    if (jenisKelamin != 'Laki-laki' && jenisKelamin != 'Perempuan') {
      jenisKelamin = 'Laki-laki';
    }

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          backgroundColor: _surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: _border),
          ),
          title: const Text(
            'Edit Mahasiswa',
            style: TextStyle(
              color: _textPrim,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _dialogField(
                  nimController,
                  'NIM 10 digit',
                  Icons.badge_rounded,
                  keyboardType: TextInputType.number,
                  maxLength: 10,
                ),
                const SizedBox(height: 12),
                _dialogField(
                  namaController,
                  'Nama Mahasiswa',
                  Icons.person_rounded,
                ),
                const SizedBox(height: 12),
                _dialogDropdown(
                  value: jenisKelamin,
                  label: 'Jenis Kelamin',
                  icon: Icons.wc_rounded,
                  items: const ['Laki-laki', 'Perempuan'],
                  onChanged: (v) {
                    setStateDialog(() => jenisKelamin = v!);
                    setState(() => jenisKelamin = v!);
                  },
                ),
                const SizedBox(height: 12),
                _dialogField(
                  prodiController,
                  'Kode Prodi IK/FIS/BIO',
                  Icons.school_rounded,
                ),
                const SizedBox(height: 12),
                _dialogField(
                  angkatanController,
                  'Angkatan 2018-2026',
                  Icons.calendar_today_rounded,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                ),
                const SizedBox(height: 12),
                _dialogField(
                  nidnDosenController,
                  'NIDN Dosen Pembimbing',
                  Icons.person_pin_rounded,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                clearForm();
                Navigator.pop(context);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton.icon(
              onPressed: () {
                if (!validasiInput(editIndex: realIndex)) return;

                setState(() {
                  AkademikService.listMahasiswa[realIndex] = Mahasiswa(
                    nim: nimController.text.trim(),
                    nama: namaController.text.trim(),
                    jenisKelamin: jenisKelamin,
                    kodeProdi: prodiController.text.trim().toUpperCase(),
                    angkatan: angkatanController.text.trim(),
                    nidnDosenPembimbing: nidnDosenController.text.trim(),
                  );
                });

                clearForm();
                Navigator.pop(context);
              },
              icon: const Icon(Icons.save_rounded, size: 16),
              label: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  Color _prodiColor(String kode) {
    switch (kode) {
      case 'IK':
        return _accent;
      case 'FIS':
        return _cyan;
      case 'BIO':
        return const Color(0xFF4CAF50);
      default:
        return const Color(0xFF9C27B0);
    }
  }

  String _initials(String nama) {
    final parts = nama.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return nama.isNotEmpty ? nama[0].toUpperCase() : '?';
  }

  InputDecoration _inputDeco(String label, IconData icon,
      {String? hint, String? helper}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      helperText: helper,
      labelStyle: const TextStyle(color: _textSec, fontSize: 13),
      hintStyle: TextStyle(color: _textSec.withValues(alpha: 0.5), fontSize: 13),
      helperStyle:
          TextStyle(color: _textSec.withValues(alpha: 0.6), fontSize: 11),
      prefixIcon: Icon(icon, color: _accent, size: 18),
      counterText: '',
      filled: true,
      fillColor: _card,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _accent, width: 1.5),
      ),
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

  Widget _dialogDropdown({
    required String value,
    required String label,
    required IconData icon,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      dropdownColor: _card,
      style: const TextStyle(color: _textPrim),
      decoration: _inputDeco(label, icon),
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: onChanged,
    );
  }

  Widget _badge(String text, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withValues(alpha: 0.25), width: 0.5),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      );

  Widget _iconBtn(IconData icon, Color color, VoidCallback onTap) => InkWell(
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
        child: Text(
          text,
          style: const TextStyle(
            color: _textSec,
            fontSize: 11,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final data = widget.kodeProdi == null
        ? AkademikService.listMahasiswa
        : AkademikService.listMahasiswa
            .where((mhs) => mhs.kodeProdi == widget.kodeProdi)
            .toList();

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: _textPrim,
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.readOnly ? 'Daftar Mahasiswa' : 'Manajemen Mahasiswa',
          style: const TextStyle(
            color: _textPrim,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Row(
        children: [
          if (!widget.readOnly)
            Container(
              width: 300,
              color: _surface,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tambah Mahasiswa',
                      style: TextStyle(
                        color: _textPrim,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 20),

                    _sectionLabel('NIM'),
                    TextField(
                      controller: nimController,
                      keyboardType: TextInputType.number,
                      maxLength: 10,
                      style: const TextStyle(color: _textPrim, fontSize: 14),
                      decoration: _inputDeco(
                        'NIM 10 digit',
                        Icons.badge_rounded,
                        hint: 'Contoh: 2406080090',
                      ),
                    ),
                    const SizedBox(height: 14),

                    _sectionLabel('NAMA MAHASISWA'),
                    TextField(
                      controller: namaController,
                      style: const TextStyle(color: _textPrim, fontSize: 14),
                      decoration: _inputDeco(
                        'Nama Mahasiswa',
                        Icons.person_rounded,
                        hint: 'Contoh: Budi Santoso',
                      ),
                    ),
                    const SizedBox(height: 14),

                    _sectionLabel('JENIS KELAMIN'),
                    DropdownButtonFormField<String>(
                      initialValue: jenisKelamin,
                      dropdownColor: _card,
                      style: const TextStyle(color: _textPrim, fontSize: 14),
                      decoration: _inputDeco('Jenis Kelamin', Icons.wc_rounded),
                      items: const [
                        DropdownMenuItem(
                          value: 'Laki-laki',
                          child: Text('Laki-laki'),
                        ),
                        DropdownMenuItem(
                          value: 'Perempuan',
                          child: Text('Perempuan'),
                        ),
                      ],
                      onChanged: (v) => setState(() => jenisKelamin = v!),
                    ),
                    const SizedBox(height: 14),

                    _sectionLabel('KODE PRODI'),
                    TextField(
                      controller: prodiController,
                      style: const TextStyle(color: _textPrim, fontSize: 14),
                      decoration: _inputDeco(
                        'Kode Prodi IK/FIS/BIO',
                        Icons.school_rounded,
                        hint: 'IK / FIS / BIO',
                      ),
                    ),
                    const SizedBox(height: 14),

                    _sectionLabel('ANGKATAN'),
                    TextField(
                      controller: angkatanController,
                      keyboardType: TextInputType.number,
                      maxLength: 4,
                      style: const TextStyle(color: _textPrim, fontSize: 14),
                      decoration: _inputDeco(
                        'Angkatan 2018-2026',
                        Icons.calendar_today_rounded,
                        hint: 'Contoh: 2024',
                      ),
                    ),
                    const SizedBox(height: 14),

                    _sectionLabel('NIDN DOSEN PEMBIMBING'),
                    TextField(
                      controller: nidnDosenController,
                      style: const TextStyle(color: _textPrim, fontSize: 14),
                      decoration: _inputDeco(
                        'NIDN Dosen Pembimbing',
                        Icons.person_pin_rounded,
                        hint: 'Contoh: D001',
                      ),
                    ),
                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton.icon(
                        onPressed: tambahMahasiswa,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _accent,
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Tambah Mahasiswa'),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: data.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final mhs = data[index];
                final realIndex = AkademikService.listMahasiswa.indexOf(mhs);
                final pc = _prodiColor(mhs.kodeProdi);

                return Container(
                  decoration: BoxDecoration(
                    color: _card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _border, width: 0.5),
                  ),
                  child: ListTile(
                    leading: Container(
                      width: 46,
                      height: 46,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: pc.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        _initials(mhs.nama),
                        style: TextStyle(
                          color: pc,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    title: Text(
                      mhs.nama,
                      style: const TextStyle(
                        color: _textPrim,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          _badge('NIM: ${mhs.nim}', _textSec),
                          _badge(mhs.kodeProdi, pc),
                          _badge(mhs.angkatan, _cyan),
                          _badge(mhs.jenisKelamin, const Color(0xFF9C27B0)),
                          _badge(
                            'PA: ${mhs.nidnDosenPembimbing}',
                            Colors.orange,
                          ),
                        ],
                      ),
                    ),
                    trailing: widget.readOnly
                        ? null
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _iconBtn(
                                Icons.edit_rounded,
                                _accent,
                                () => editMahasiswa(realIndex),
                              ),
                              const SizedBox(width: 6),
                              _iconBtn(
                                Icons.delete_rounded,
                                _danger,
                                () => hapusMahasiswa(realIndex),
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
    );
  }
}