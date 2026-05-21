import 'package:flutter/material.dart';
import '../../models/kelas_kuliah.dart';
import '../../service/akademik_service.dart';
import '../share/login_screen.dart';

class KrsKhsMahasiswaScreen extends StatefulWidget {
  final String nim;
  final String kodeProdi;
  final String namaMahasiswa;

  const KrsKhsMahasiswaScreen({
    super.key,
    required this.nim,
    required this.kodeProdi,
    required this.namaMahasiswa,
  });

  @override
  State<KrsKhsMahasiswaScreen> createState() => _KrsKhsMahasiswaScreenState();
}

class _KrsKhsMahasiswaScreenState extends State<KrsKhsMahasiswaScreen> {
  String semesterDipilih = '20241';
  List<KelasKuliah> krsDraft = [];

  // ── Palette ────────────────────────────────────────────────────────
  static const Color _bg       = Color(0xFF07111E);
  static const Color _surface  = Color(0xFF0D1E33);
  static const Color _card     = Color(0xFF112540);
  static const Color _card2    = Color(0xFF152B4A);
  static const Color _border   = Color(0xFF1C3454);
  static const Color _accent   = Color(0xFF3B9EFF);
  static const Color _accentDim = Color(0xFF1A6EC7);
  static const Color _cyan     = Color(0xFF00D2E6);
  static const Color _green    = Color(0xFF34D399);
  static const Color _amber    = Color(0xFFFBBF24);
  static const Color _textPrim = Color(0xFFEFF6FF);
  static const Color _textSec  = Color(0xFF7B97B5);
  static const Color _textMid  = Color(0xFFB0C8E0);
  static const Color _danger   = Color(0xFFFC5C5C);
  static const Color _purple   = Color(0xFFA78BFA);

  // ── Logic (unchanged) ─────────────────────────────────────────────
  String namaProdi() {
    if (widget.kodeProdi == 'IK')  return 'Ilmu Komputer';
    if (widget.kodeProdi == 'FIS') return 'Fisika';
    if (widget.kodeProdi == 'BIO') return 'Biologi';
    return widget.kodeProdi;
  }

  Color _prodiColor() {
    if (widget.kodeProdi == 'IK')  return _accent;
    if (widget.kodeProdi == 'FIS') return _cyan;
    if (widget.kodeProdi == 'BIO') return _green;
    return _accent;
  }

  Color _nilaiColor(String? huruf) {
    switch (huruf) {
      case 'A': return _green;
      case 'B': return _accent;
      case 'C': return _amber;
      case 'D': return const Color(0xFFFF7043);
      case 'E': return _danger;
      default:  return _textSec;
    }
  }

  Color _statusColor(String status) {
    if (status == 'disetujui') return _green;
    if (status == 'ditolak')   return _danger;
    return _amber;
  }

  int hitungSksDraft() => krsDraft.fold<int>(0, (total, kelas) {
        final mk = AkademikService.listMK.firstWhere(
          (m) => m.kode == kelas.kodeMatkul,
        );
        return total + mk.sks;
      });

  void ambilKelas(KelasKuliah kelas) {
    final sudahAdaDiDraft     = krsDraft.any((k) => k.id == kelas.id);
    final sudahPernahDiajukan = AkademikService.listKrs.any(
      (krs) => krs['nim'] == widget.nim && krs['kodeKelas'] == kelas.id,
    );
    final mk = AkademikService.listMK.firstWhere(
      (m) => m.kode == kelas.kodeMatkul,
    );
    final totalSksSekarang = hitungSksDraft();
    if (sudahAdaDiDraft) { _snack('Kelas sudah masuk draft KRS'); return; }
    if (sudahPernahDiajukan) { _snack('Kelas sudah pernah diajukan'); return; }
    if (kelas.jumlahPeserta >= kelas.kapasitas) { _snack('Kapasitas kelas sudah penuh'); return; }
    if (totalSksSekarang + mk.sks > 24) { _snack('Total SKS melebihi batas maksimal 24 SKS'); return; }
    setState(() => krsDraft.add(kelas));
    _snack('Mata kuliah berhasil ditambahkan (${totalSksSekarang + mk.sks}/24 SKS)');
  }

  void hapusDraft(KelasKuliah kelas) {
    setState(() => krsDraft.removeWhere((k) => k.id == kelas.id));
    _snack('Mata kuliah dihapus dari draft');
  }

  void ajukanKrs() {
    if (krsDraft.isEmpty) { _snack('Belum ada mata kuliah dipilih'); return; }
    final mahasiswa = AkademikService.listMahasiswa.firstWhere(
      (m) => m.nim == widget.nim,
    );
    setState(() {
      for (var kelas in krsDraft) {
        final mk = AkademikService.listMK.firstWhere(
          (m) => m.kode == kelas.kodeMatkul,
        );
        AkademikService.listKrs.add({
          'nim': widget.nim,
          'namaMahasiswa': mahasiswa.nama,
          'kodeMk': mk.kode,
          'namaMk': mk.nama,
          'kodeKelas': kelas.id,
          'namaKelas': kelas.namaKelas,
          'nidnDosenPembimbing': mahasiswa.nidnDosenPembimbing,
          'status': 'menunggu',
        });
      }
      krsDraft.clear();
    });
    _snack('KRS berhasil diajukan ke dosen');
  }

  void batalPengajuan(KelasKuliah kelas) {
    setState(() {
      AkademikService.listKrs.removeWhere(
        (krs) =>
            krs['nim'] == widget.nim &&
            krs['kodeKelas'] == kelas.id &&
            krs['status'] == 'menunggu',
      );
    });
    _snack('Pengajuan KRS dibatalkan');
  }

  void logout() => Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );

  void _snack(String msg) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: _card2,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );

  // ══════════════════════════════════════════════════════════════════
  // UI HELPERS
  // ══════════════════════════════════════════════════════════════════

  Widget _badge(String text, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.13),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.35), width: 0.8),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
      );

  Widget _sectionTitle(String title,
      {IconData? icon, Widget? trailing, Color? color}) {
    final c = color ?? _accent;
    return Row(
      children: [
        Container(
          width: 3,
          height: 18,
          decoration: BoxDecoration(
            color: c,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        if (icon != null) ...[
          Icon(icon, color: c, size: 16),
          const SizedBox(width: 6),
        ],
        Text(
          title,
          style: const TextStyle(
            color: _textPrim,
            fontSize: 14,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
        const Spacer(),
        if (trailing != null) trailing,
      ],
    );
  }

  Widget _statCard(String label, String value,
      {Color? valueColor, IconData? icon}) =>
      Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, color: _textSec, size: 12),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    label,
                    style: const TextStyle(
                      color: _textSec,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                value,
                style: TextStyle(
                  color: valueColor ?? _textPrim,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      );

  Widget _tableHeader(List<({String label, int flex})> cols) => Container(
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
          border: Border(bottom: BorderSide(color: _border)),
        ),
        child: Row(
          children: cols
              .map((col) => Expanded(
                    flex: col.flex,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 11),
                      child: Text(
                        col.label.toUpperCase(),
                        style: const TextStyle(
                          color: _textSec,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ))
              .toList(),
        ),
      );

  Widget _cell(String text,
      {int flex = 1, Color? color, FontWeight? fw, double? size}) =>
      Expanded(
        flex: flex,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Text(
            text,
            style: TextStyle(
              color: color ?? _textPrim,
              fontSize: size ?? 13,
              fontWeight: fw,
            ),
          ),
        ),
      );

  Widget _cellW(Widget child, {int flex = 1}) => Expanded(
        flex: flex,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: child,
        ),
      );

  Widget _table({
    required List<({String label, int flex})> cols,
    required List<Widget> rows,
  }) =>
      Container(
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Column(children: [_tableHeader(cols), ...rows]),
        ),
      );

  Widget _rowDiv() =>
      Divider(height: 1, thickness: 1, color: _border.withValues(alpha: 0.5));

  Widget _empty(String msg, {IconData icon = Icons.inbox_rounded}) =>
      Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 40),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _border),
        ),
        child: Column(
          children: [
            Icon(icon, color: _textSec.withValues(alpha: 0.35), size: 34),
            const SizedBox(height: 10),
            Text(
              msg,
              style: const TextStyle(
                color: _textSec,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );

  // ══════════════════════════════════════════════════════════════════
  // BUILD
  // ══════════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    final pc            = _prodiColor();
    final totalSksDraft = hitungSksDraft();
    const int batasSks  = 24;
    final sksColor = totalSksDraft >= batasSks
        ? _danger
        : totalSksDraft >= 18
            ? _amber
            : pc;

    final kelasProdi = AkademikService.listKelas
        .where((k) =>
            k.kodeMatkul.startsWith(widget.kodeProdi) &&
            k.semester == '20241')
        .toList();

    final krsDisetujui = AkademikService.listKrs
        .where((k) => k['nim'] == widget.nim && k['status'] == 'disetujui')
        .toList();

    final khs = AkademikService.listNilai.where((nilai) {
      final kelas = AkademikService.listKelas.firstWhere(
        (k) => k.id == nilai.idKelas,
      );
      return nilai.nim == widget.nim && kelas.semester == semesterDipilih;
    }).toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: _bg,

        // ─── AppBar ──────────────────────────────────────────────
        appBar: AppBar(
          backgroundColor: _surface,
          elevation: 0,
          automaticallyImplyLeading: false,
          title: Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: pc.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: pc.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.school_rounded, color: pc, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      namaProdi(),
                      style: TextStyle(
                        color: pc,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: TextButton.icon(
                onPressed: logout,
                icon: const Icon(Icons.logout_rounded, color: _danger, size: 15),
                label: const Text(
                  'Keluar',
                  style: TextStyle(
                    color: _danger,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: TextButton.styleFrom(
                  backgroundColor: _danger.withValues(alpha: 0.08),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(46),
            child: Container(
              decoration: BoxDecoration(
                border: Border(
                    top: BorderSide(color: _border.withValues(alpha: 0.6))),
              ),
              child: TabBar(
                indicatorColor: pc,
                indicatorWeight: 2.5,
                indicatorSize: TabBarIndicatorSize.label,
                labelColor: pc,
                unselectedLabelColor: _textSec,
                labelStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
                tabs: [
                  Tab(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.edit_document, size: 15),
                        const SizedBox(width: 6),
                        const Text('KRS'),
                      ],
                    ),
                  ),
                  Tab(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.bar_chart_rounded, size: 15),
                        const SizedBox(width: 6),
                        const Text('KHS'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        body: Column(
          children: [
            // ─── Identity strip ───────────────────────────────
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: _surface,
                border: Border(bottom: BorderSide(color: _border)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: pc.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                      border: Border.all(color: pc.withValues(alpha: 0.35)),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      widget.namaMahasiswa.isNotEmpty
                          ? widget.namaMahasiswa[0].toUpperCase()
                          : '?',
                      style: TextStyle(
                        color: pc,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.namaMahasiswa,
                          style: const TextStyle(
                            color: _textPrim,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          namaProdi(),
                          style: const TextStyle(
                              color: _textSec, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  _badge('NIM  ${widget.nim}', _textSec),
                ],
              ),
            ),

            // ─── Tab views ────────────────────────────────────
            Expanded(
              child: TabBarView(
                children: [

                  // ════════════════════════════════════════════
                  // KRS TAB
                  // ════════════════════════════════════════════
                  SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        // Stat row
                        Row(
                          children: [
                            _statCard('Semester', '20241',
                                icon: Icons.calendar_today_rounded),
                            const SizedBox(width: 10),
                            _statCard('Batas SKS', '$batasSks SKS',
                                icon: Icons.book_rounded),
                            const SizedBox(width: 10),
                            _statCard('SKS Draft', '$totalSksDraft / $batasSks',
                                valueColor: sksColor,
                                icon: Icons.layers_rounded),
                            const SizedBox(width: 10),
                            _statCard(
                                'Disetujui', '${krsDisetujui.length} MK',
                                valueColor: _green,
                                icon: Icons.check_circle_outline_rounded),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Draft section
                        _sectionTitle(
                          'Draft KRS',
                          icon: Icons.edit_note_rounded,
                          color: _amber,
                          trailing:
                              _badge('$totalSksDraft / $batasSks SKS', sksColor),
                        ),
                        const SizedBox(height: 12),

                        krsDraft.isEmpty
                            ? _empty('Belum ada mata kuliah dipilih',
                                icon: Icons.playlist_add_rounded)
                            : _table(
                                cols: [
                                  (label: 'Mata Kuliah', flex: 5),
                                  (label: 'Kode', flex: 2),
                                  (label: 'SKS', flex: 1),
                                  (label: 'Status', flex: 2),
                                  (label: '', flex: 1),
                                ],
                                rows: [
                                  ...krsDraft.asMap().entries.map((e) {
                                    final i     = e.key;
                                    final kelas = e.value;
                                    final mk = AkademikService.listMK
                                        .firstWhere(
                                            (m) => m.kode == kelas.kodeMatkul);
                                    return Column(children: [
                                      if (i > 0) _rowDiv(),
                                      Row(children: [
                                        _cellW(
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(mk.nama,
                                                  style: const TextStyle(
                                                    color: _textPrim,
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w600,
                                                  )),
                                              Text('Kelas ${kelas.namaKelas}',
                                                  style: const TextStyle(
                                                      color: _textSec,
                                                      fontSize: 11)),
                                            ],
                                          ),
                                          flex: 5,
                                        ),
                                        _cell(mk.kode,
                                            flex: 2, color: _textMid),
                                        _cell('${mk.sks}',
                                            flex: 1,
                                            color: pc,
                                            fw: FontWeight.w700),
                                        _cellW(_badge('Draft', _amber),
                                            flex: 2),
                                        _cellW(
                                          GestureDetector(
                                            onTap: () => hapusDraft(kelas),
                                            child: Container(
                                              padding: const EdgeInsets.all(6),
                                              decoration: BoxDecoration(
                                                color: _danger
                                                    .withValues(alpha: 0.1),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                                border: Border.all(
                                                    color: _danger.withValues(
                                                        alpha: 0.3)),
                                              ),
                                              child: const Icon(
                                                  Icons.delete_outline_rounded,
                                                  color: _danger,
                                                  size: 15),
                                            ),
                                          ),
                                          flex: 1,
                                        ),
                                      ]),
                                    ]);
                                  }),
                                  _rowDiv(),
                                  // total row
                                  Container(
                                    color: _surface.withValues(alpha: 0.7),
                                    child: Row(children: [
                                      _cellW(
                                        const Text('Total SKS',
                                            style: TextStyle(
                                                color: _textSec,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600)),
                                        flex: 5,
                                      ),
                                      _cellW(const SizedBox(), flex: 2),
                                      _cellW(
                                        Text('$totalSksDraft',
                                            style: TextStyle(
                                                color: sksColor,
                                                fontSize: 16,
                                                fontWeight: FontWeight.w800)),
                                        flex: 1,
                                      ),
                                      _cellW(const SizedBox(), flex: 2),
                                      _cellW(const SizedBox(), flex: 1),
                                    ]),
                                  ),
                                ],
                              ),

                        if (krsDraft.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                    colors: [pc, _accentDim]),
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: pc.withValues(alpha: 0.3),
                                    blurRadius: 14,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ElevatedButton.icon(
                                onPressed: ajukanKrs,
                                icon: const Icon(Icons.send_rounded, size: 16),
                                label: const Text(
                                  'Ajukan KRS ke Dosen',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  foregroundColor: Colors.white,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 15),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],

                        const SizedBox(height: 28),

                        // Available classes
                        _sectionTitle(
                          'Kelas Tersedia',
                          icon: Icons.class_rounded,
                          color: pc,
                          trailing: _badge('Sem. 20241', _textSec),
                        ),
                        const SizedBox(height: 12),

                        kelasProdi.isEmpty
                            ? _empty('Belum ada kelas tersedia')
                            : _table(
                                cols: [
                                  (label: 'Nama Kelas', flex: 4),
                                  (label: 'Dosen', flex: 3),
                                  (label: 'SKS', flex: 1),
                                  (label: 'Kapasitas', flex: 2),
                                  (label: 'Status', flex: 2),
                                  (label: 'Aksi', flex: 2),
                                ],
                                rows: kelasProdi.asMap().entries.map((e) {
                                  final i     = e.key;
                                  final kelas = e.value;
                                  final mk = AkademikService.listMK
                                      .firstWhere(
                                          (m) => m.kode == kelas.kodeMatkul);
                                  final dosen = AkademikService.listDosen
                                      .firstWhere(
                                          (d) => d.nidn == kelas.nidnDosen);
                                  final pengajuan =
                                      AkademikService.listKrs.where(
                                    (krs) =>
                                        krs['nim'] == widget.nim &&
                                        krs['kodeKelas'] == kelas.id,
                                  );
                                  final sudahDiajukan  = pengajuan.isNotEmpty;
                                  final status = sudahDiajukan
                                      ? pengajuan.first['status'].toString()
                                      : '';
                                  final sudahDisetujui =
                                      status == 'disetujui';
                                  final sudahAdaDiDraft =
                                      krsDraft.any((k) => k.id == kelas.id);
                                  final penuh =
                                      kelas.jumlahPeserta >= kelas.kapasitas;

                                  final String aksiLabel;
                                  final Color aksiColor;
                                  if (sudahDisetujui) {
                                    aksiLabel = 'Aktif';
                                    aksiColor = _green;
                                  } else if (sudahDiajukan) {
                                    aksiLabel = 'Batal';
                                    aksiColor = _amber;
                                  } else if (sudahAdaDiDraft) {
                                    aksiLabel = 'Dipilih';
                                    aksiColor = _textSec;
                                  } else {
                                    aksiLabel = 'Ambil';
                                    aksiColor = pc;
                                  }

                                  return Column(children: [
                                    if (i > 0) _rowDiv(),
                                    Row(children: [
                                      _cellW(
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(mk.nama,
                                                style: const TextStyle(
                                                  color: _textPrim,
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w600,
                                                )),
                                            Text(
                                              'Kelas ${kelas.namaKelas}  ·  ${mk.kode}',
                                              style: const TextStyle(
                                                  color: _textSec, fontSize: 11),
                                            ),
                                          ],
                                        ),
                                        flex: 4,
                                      ),
                                      _cell(dosen.nama,
                                          flex: 3,
                                          color: _textMid,
                                          size: 12),
                                      _cell('${mk.sks}',
                                          flex: 1,
                                          color: pc,
                                          fw: FontWeight.w700),
                                      _cellW(
                                        Row(children: [
                                          Text('${kelas.jumlahPeserta}',
                                              style: TextStyle(
                                                  color: penuh
                                                      ? _danger
                                                      : _green,
                                                  fontSize: 13,
                                                  fontWeight:
                                                      FontWeight.w700)),
                                          Text('/${kelas.kapasitas}',
                                              style: const TextStyle(
                                                  color: _textSec,
                                                  fontSize: 12)),
                                        ]),
                                        flex: 2,
                                      ),
                                      _cellW(
                                        sudahDiajukan
                                            ? _badge(status,
                                                _statusColor(status))
                                            : sudahAdaDiDraft
                                                ? _badge('Draft', _amber)
                                                : const SizedBox.shrink(),
                                        flex: 2,
                                      ),
                                      _cellW(
                                        GestureDetector(
                                          onTap: () {
                                            if (sudahDisetujui) return;
                                            if (sudahDiajukan &&
                                                status == 'menunggu') {
                                              batalPengajuan(kelas);
                                            } else if (!sudahDiajukan &&
                                                !sudahAdaDiDraft) {
                                              ambilKelas(kelas);
                                            }
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 7),
                                            decoration: BoxDecoration(
                                              color: aksiColor
                                                  .withValues(alpha: 0.12),
                                              borderRadius:
                                                  BorderRadius.circular(7),
                                              border: Border.all(
                                                  color: aksiColor.withValues(
                                                      alpha: 0.35)),
                                            ),
                                            child: Text(aksiLabel,
                                                style: TextStyle(
                                                    color: aksiColor,
                                                    fontSize: 12,
                                                    fontWeight:
                                                        FontWeight.w700)),
                                          ),
                                        ),
                                        flex: 2,
                                      ),
                                    ]),
                                  ]);
                                }).toList(),
                              ),

                        const SizedBox(height: 24),
                      ],
                    ),
                  ),

                  // ════════════════════════════════════════════
                  // KHS TAB
                  // ════════════════════════════════════════════
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        _sectionTitle(
                          'Kartu Hasil Studi',
                          icon: Icons.bar_chart_rounded,
                          color: _purple,
                        ),
                        const SizedBox(height: 12),

                        // Semester picker
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 2),
                          decoration: BoxDecoration(
                            color: _card,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: _border),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: semesterDipilih,
                              dropdownColor: _card2,
                              style: const TextStyle(
                                  color: _textPrim, fontSize: 13),
                              icon: const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: _textSec),
                              isExpanded: true,
                              items: const [
                                DropdownMenuItem(
                                    value: '20241',
                                    child:
                                        Text('Semester Gasal 2024/2025')),
                                DropdownMenuItem(
                                    value: '20242',
                                    child:
                                        Text('Semester Genap 2024/2025')),
                              ],
                              onChanged: (value) =>
                                  setState(() => semesterDipilih = value!),
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        Expanded(
                          child: khs.isEmpty
                              ? _empty(
                                  'Belum ada data KHS untuk semester ini',
                                  icon: Icons.bar_chart_rounded)
                              : _table(
                                  cols: [
                                    (label: 'Mata Kuliah', flex: 5),
                                    (label: 'Kode', flex: 2),
                                    (label: 'SKS', flex: 1),
                                    (label: 'Nilai', flex: 2),
                                    (label: 'Angka', flex: 2),
                                  ],
                                  rows: khs.asMap().entries.map((e) {
                                    final i     = e.key;
                                    final nilai = e.value;
                                    final kelas =
                                        AkademikService.listKelas.firstWhere(
                                            (k) => k.id == nilai.idKelas);
                                    final mk = AkademikService.listMK
                                        .firstWhere((m) =>
                                            m.kode == kelas.kodeMatkul);
                                    final nc =
                                        _nilaiColor(nilai.nilaiHuruf);
                                    return Column(children: [
                                      if (i > 0) _rowDiv(),
                                      Row(children: [
                                        _cell(mk.nama,
                                            flex: 5,
                                            fw: FontWeight.w600),
                                        _cell(mk.kode,
                                            flex: 2, color: _textSec),
                                        _cell('${mk.sks}', flex: 1),
                                        _cellW(
                                          Container(
                                            width: 34,
                                            height: 34,
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              color: nc.withValues(alpha: 0.15),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              border: Border.all(
                                                  color: nc.withValues(
                                                      alpha: 0.4)),
                                            ),
                                            child: Text(
                                              nilai.nilaiHuruf ?? '-',
                                              style: TextStyle(
                                                  color: nc,
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 15),
                                            ),
                                          ),
                                          flex: 2,
                                        ),
                                        _cellW(
                                          Text(
                                            '${nilai.nilaiAngka ?? '-'}',
                                            style: TextStyle(
                                                color: nc,
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700),
                                          ),
                                          flex: 2,
                                        ),
                                      ]),
                                    ]);
                                  }).toList(),
                                ),
                        ),

                        if (khs.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: _purple.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                  color: _purple.withValues(alpha: 0.2)),
                            ),
                            child: Row(children: [
                              const Icon(Icons.auto_graph_rounded,
                                  color: _purple, size: 15),
                              const SizedBox(width: 8),
                              Text(
                                'Total ${khs.length} mata kuliah · Semester $semesterDipilih',
                                style: const TextStyle(
                                    color: _textMid,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500),
                              ),
                            ]),
                          ),
                        ],

                        const SizedBox(height: 4),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}