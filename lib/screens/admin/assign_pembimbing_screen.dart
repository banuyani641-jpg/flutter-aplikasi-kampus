import 'package:flutter/material.dart';
import '../../models/dosen.dart';
import '../../models/mahasiswa.dart';
import '../../service/akademik_service.dart';

class AssignPembimbingScreen extends StatefulWidget {
  final String kodeProdi;

  const AssignPembimbingScreen({super.key, required this.kodeProdi});

  @override
  State<AssignPembimbingScreen> createState() => _AssignPembimbingScreenState();
}

class _AssignPembimbingScreenState extends State<AssignPembimbingScreen> {
  static const Color _bg = Color(0xFF07111F);
  static const Color _surface = Color(0xFF0F1A2E);
  static const Color _card = Color(0xFF1A2F4A);
  static const Color _border = Color(0xFF1E3A5F);
  static const Color _primary = Color(0xFF6C63FF);
  static const Color _teal = Color(0xFF00D4B1);
  static const Color _gold = Color(0xFFFFB547);
  static const Color _textPrim = Color(0xFFE8F4FD);
  static const Color _textSec = Color(0xFF90A4AE);

  String? _selectedMahasiswaNim;
  String? _selectedDosenNidn;

  List<Mahasiswa> get _listMahasiswa => AkademikService.listMahasiswa
      .where((m) => m.kodeProdi == widget.kodeProdi)
      .toList();

  List<Dosen> get _listDosen => AkademikService.listDosen
      .where((d) => d.kodeProdi == widget.kodeProdi)
      .toList();

  Mahasiswa? get _selectedMahasiswa => _selectedMahasiswaNim == null
      ? null
      : AkademikService.listMahasiswa
          .firstWhere((m) => m.nim == _selectedMahasiswaNim);

  Dosen? get _dosenSekarang => _selectedMahasiswa == null
      ? null
      : AkademikService.listDosen.firstWhere(
          (d) => d.nidn == _selectedMahasiswa!.nidnDosenPembimbing,
          orElse: () => Dosen(nidn: '-', nama: 'Tidak ditemukan', kodeProdi: ''),
        );

  void _simpan() {
    if (_selectedMahasiswaNim == null || _selectedDosenNidn == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih mahasiswa dan dosen terlebih dahulu')),
      );
      return;
    }

    final idx = AkademikService.listMahasiswa
        .indexWhere((m) => m.nim == _selectedMahasiswaNim);

    if (idx == -1) return;

    final mhs = AkademikService.listMahasiswa[idx];

    setState(() {
      AkademikService.listMahasiswa[idx] = Mahasiswa(
        nim: mhs.nim,
        nama: mhs.nama,
        jenisKelamin: mhs.jenisKelamin,
        kodeProdi: mhs.kodeProdi,
        angkatan: mhs.angkatan,
        nidnDosenPembimbing: _selectedDosenNidn!,
      );
      _selectedDosenNidn = null;
      _selectedMahasiswaNim = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: _teal,
        content: const Text(
          'Dosen pembimbing berhasil diperbarui!',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  String _initials(String nama) {
    final parts = nama.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return nama.isNotEmpty ? nama[0].toUpperCase() : '?';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: _textPrim, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Assign Dosen Pembimbing',
          style: TextStyle(color: _textPrim, fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── INFO HEADER ──
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: _primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _primary.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded, color: _primary, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Pilih mahasiswa, lalu pilih dosen pembimbing akademik (PA) yang baru.',
                      style: TextStyle(
                        color: _textPrim.withValues(alpha: 0.85),
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── PILIH MAHASISWA ──
            const Text(
              'Pilih Mahasiswa',
              style: TextStyle(color: _textSec, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.5),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: _card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _border),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedMahasiswaNim,
                  isExpanded: true,
                  dropdownColor: _card,
                  hint: Text('-- Pilih Mahasiswa --', style: TextStyle(color: _textSec.withValues(alpha: 0.7))),
                  items: _listMahasiswa.map((mhs) {
                    return DropdownMenuItem<String>(
                      value: mhs.nim,
                      child: Text(
                        '${mhs.nama} (${mhs.nim})',
                        style: const TextStyle(color: _textPrim, fontSize: 14),
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() {
                    _selectedMahasiswaNim = val;
                    _selectedDosenNidn = null;
                  }),
                ),
              ),
            ),

            // ── INFO MAHASISWA TERPILIH ──
            if (_selectedMahasiswa != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _teal.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _initials(_selectedMahasiswa!.nama),
                        style: const TextStyle(color: _teal, fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_selectedMahasiswa!.nama,
                              style: const TextStyle(color: _textPrim, fontSize: 14, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text('NIM: ${_selectedMahasiswa!.nim}  |  Angkatan: ${_selectedMahasiswa!.angkatan}',
                              style: const TextStyle(color: _textSec, fontSize: 12)),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.person_pin_rounded, color: _gold, size: 14),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  'PA Saat Ini: ${_dosenSekarang?.nama ?? '-'}',
                                  style: const TextStyle(color: _gold, fontSize: 12, fontWeight: FontWeight.w500),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 24),

            // ── PILIH DOSEN BARU ──
            const Text(
              'Pilih Dosen Pembimbing Baru',
              style: TextStyle(color: _textSec, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.5),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: _card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _border),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedDosenNidn,
                  isExpanded: true,
                  dropdownColor: _card,
                  hint: Text('-- Pilih Dosen --', style: TextStyle(color: _textSec.withValues(alpha: 0.7))),
                  items: _listDosen.map((dosen) {
                    return DropdownMenuItem<String>(
                      value: dosen.nidn,
                      child: Text(
                        '${dosen.nama} (${dosen.nidn})',
                        style: const TextStyle(color: _textPrim, fontSize: 14),
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _selectedDosenNidn = val),
                ),
              ),
            ),

            const SizedBox(height: 32),

            // ── TOMBOL SIMPAN ──
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _simpan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                icon: const Icon(Icons.save_rounded, size: 20),
                label: const Text('Simpan Pembimbing', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              ),
            ),

            const SizedBox(height: 32),

            // ── DAFTAR SEMUA MAHASISWA + PA NYA ──
            Row(
              children: [
                Container(width: 4, height: 18, decoration: BoxDecoration(color: _teal, borderRadius: BorderRadius.circular(4))),
                const SizedBox(width: 10),
                const Text('Daftar Pembimbing Saat Ini',
                    style: TextStyle(color: _textPrim, fontSize: 14, fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 14),

            ..._listMahasiswa.map((mhs) {
              final dosen = AkademikService.listDosen.firstWhere(
                (d) => d.nidn == mhs.nidnDosenPembimbing,
                orElse: () => Dosen(nidn: '-', nama: 'Belum diassign', kodeProdi: ''),
              );
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _border, width: 0.5),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(_initials(mhs.nama),
                          style: const TextStyle(color: _primary, fontSize: 13, fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(mhs.nama,
                              style: const TextStyle(color: _textPrim, fontSize: 13, fontWeight: FontWeight.w600),
                              overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 3),
                          Text(mhs.nim, style: const TextStyle(color: _textSec, fontSize: 11)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('PA:', style: TextStyle(color: _textSec, fontSize: 10)),
                        const SizedBox(height: 2),
                        Text(dosen.nama,
                            style: const TextStyle(color: _gold, fontSize: 12, fontWeight: FontWeight.w600),
                            overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}