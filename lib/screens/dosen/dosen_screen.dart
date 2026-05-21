import 'package:flutter/material.dart';
import '../../models/nilai.dart';
import '../../service/akademik_service.dart';
import '../share/login_screen.dart';
import 'input_nilai_dosen_screen.dart';

class DosenScreen extends StatefulWidget {
  final String kodeProdi;
  final String namaDosen;

  const DosenScreen({
    super.key,
    required this.kodeProdi,
    required this.namaDosen,
  });

  @override
  State<DosenScreen> createState() => _DosenScreenState();
}

class _DosenScreenState extends State<DosenScreen> {

  String get nidnDosen {
    final dosen = AkademikService.listDosen.firstWhere(
      (d) => d.nama == widget.namaDosen,
    );

    return dosen.nidn;
  }

  void logout(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
    );
  }

  String namaProdi() {
    if (widget.kodeProdi == 'IK') {
      return 'Ilmu Komputer';
    }

    if (widget.kodeProdi == 'FIS') {
      return 'Fisika';
    }

    if (widget.kodeProdi == 'BIO') {
      return 'Biologi';
    }

    return widget.kodeProdi;
  }

  void setujuiKrs(Map<String, dynamic> krs) {

    setState(() {

      krs['status'] = 'disetujui';

      AkademikService.listNilai.add(
        Nilai(
          nim: krs['nim'],
          idKelas: krs['kodeKelas'],
          nilaiAngka: null,
          nilaiHuruf: null,
        ),
      );

      final kelas =
          AkademikService.listKelas.firstWhere(
        (k) => k.id == krs['kodeKelas'],
      );

      kelas.jumlahPeserta++;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'KRS berhasil disetujui',
        ),
      ),
    );
  }

  void tolakKrs(Map<String, dynamic> krs) {

    setState(() {
      krs['status'] = 'ditolak';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'KRS ditolak',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    const Color bgDark = Color(0xFF07111F);
    const Color bgCard = Color(0xFF0F1A2E);
    const Color primary = Color(0xFF6C63FF);
    const Color teal = Color(0xFF00D4B1);
    const Color gold = Color(0xFFFFB547);

    final initials = widget.namaDosen
        .trim()
        .split(' ')
        .take(2)
        .map(
          (e) => e.isNotEmpty
              ? e[0].toUpperCase()
              : '',
        )
        .join();

    final pengajuanKrs =
        AkademikService.listKrs.where(
      (krs) =>
          krs['nidnDosenPembimbing'] ==
              nidnDosen &&
          krs['status'] == 'menunggu',
    ).toList();

    return Scaffold(
      backgroundColor: bgDark,

      body: CustomScrollView(
        slivers: [

          SliverAppBar(
            expandedHeight: 230,
            pinned: true,
            backgroundColor: bgCard,
            foregroundColor: Colors.white,
            automaticallyImplyLeading: false,
            elevation: 0,

            actions: [
              Padding(
                padding:
                    const EdgeInsets.only(
                  right: 14,
                ),

                child: TextButton.icon(
                  onPressed: () =>
                      logout(context),

                  icon: const Icon(
                    Icons.logout_rounded,
                    color: Color(0xFFFF6B6B),
                    size: 18,
                  ),

                  label: const Text(
                    'Keluar',
                    style: TextStyle(
                      color:
                          Color(0xFFFF6B6B),
                      fontWeight:
                          FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),

                  style:
                      TextButton.styleFrom(
                    backgroundColor:
                        const Color(
                      0xFFFF6B6B,
                    ).withValues(
                      alpha: 0.1,
                    ),

                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(
                        10,
                      ),

                      side:
                          const BorderSide(
                        color: Color(
                          0xFFFF6B6B,
                        ),
                        width: 0.8,
                      ),
                    ),
                  ),
                ),
              ),
            ],

            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration:
                    const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF1A0A3E),
                      Color(0xFF0A1628),
                      Color(0xFF07111F),
                    ],
                    begin:
                        Alignment.topLeft,
                    end: Alignment
                        .bottomRight,
                  ),
                ),

                child: SafeArea(
                  child: Padding(
                    padding:
                        const EdgeInsets.all(
                      24,
                    ),

                    child: Column(
                      mainAxisAlignment:
                          MainAxisAlignment.end,
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,

                      children: [

                        Row(
                          children: [

                            Container(
                              width: 54,
                              height: 54,

                              decoration:
                                  BoxDecoration(
                                gradient:
                                    const LinearGradient(
                                  colors: [
                                    primary,
                                    Color(
                                      0xFF8B5CF6,
                                    ),
                                  ],
                                ),

                                borderRadius:
                                    BorderRadius.circular(
                                  16,
                                ),
                              ),

                              child: Center(
                                child: Text(
                                  initials,

                                  style:
                                      const TextStyle(
                                    color:
                                        Colors.white,
                                    fontSize:
                                        20,
                                    fontWeight:
                                        FontWeight
                                            .w800,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(
                              width: 14,
                            ),

                            Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment
                                      .start,

                              children: [

                                Container(
                                  padding:
                                      const EdgeInsets.symmetric(
                                    horizontal:
                                        10,
                                    vertical: 3,
                                  ),

                                  decoration:
                                      BoxDecoration(
                                    color: gold
                                        .withValues(
                                      alpha:
                                          0.15,
                                    ),

                                    borderRadius:
                                        BorderRadius.circular(
                                      20,
                                    ),
                                  ),

                                  child:
                                      const Text(
                                    'DOSEN',

                                    style:
                                        TextStyle(
                                      color:
                                          gold,
                                      fontSize:
                                          10,
                                      fontWeight:
                                          FontWeight
                                              .w700,
                                    ),
                                  ),
                                ),

                                const SizedBox(
                                  height: 4,
                                ),

                                Text(
                                  'SIADIKNONA · UNDANA',

                                  style:
                                      TextStyle(
                                    color: Colors
                                        .white
                                        .withValues(
                                      alpha:
                                          0.45,
                                    ),

                                    fontSize:
                                        11,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(
                          height: 18,
                        ),

                        Text(
                          'Selamat datang,',

                          style: TextStyle(
                            color: Colors
                                .white
                                .withValues(
                              alpha: 0.55,
                            ),

                            fontSize: 13,
                          ),
                        ),

                        const SizedBox(
                          height: 2,
                        ),

                        Text(
                          widget.namaDosen,

                          style:
                              const TextStyle(
                            color:
                                Colors.white,
                            fontSize: 24,
                            fontWeight:
                                FontWeight
                                    .w800,
                          ),
                        ),

                        const SizedBox(
                          height: 6,
                        ),

                        Row(
                          children: [

                            Icon(
                              Icons
                                  .school_rounded,
                              color: teal
                                  .withValues(
                                alpha: 0.8,
                              ),
                              size: 14,
                            ),

                            const SizedBox(
                              width: 5,
                            ),

                            Text(
                              'Program Studi ${namaProdi()}',

                              style:
                                  TextStyle(
                                color: teal
                                    .withValues(
                                  alpha: 0.85,
                                ),

                                fontSize:
                                    13,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding:
                  const EdgeInsets.all(
                20,
              ),

              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,

                children: [

                  const Text(
                    'Pengajuan KRS Mahasiswa',

                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight:
                          FontWeight.w700,
                    ),
                  ),

                  const SizedBox(
                    height: 16,
                  ),

                  if (pengajuanKrs
                      .isEmpty)

                    Container(
                      width:
                          double.infinity,

                      padding:
                          const EdgeInsets
                              .all(20),

                      decoration:
                          BoxDecoration(
                        color: bgCard,

                        borderRadius:
                            BorderRadius
                                .circular(
                          16,
                        ),
                      ),

                      child: const Text(
                        'Belum ada pengajuan KRS',

                        style: TextStyle(
                          color:
                              Colors.white70,
                        ),
                      ),
                    ),

                  ...pengajuanKrs.map(
                    (krs) {

                      return Container(
                        margin:
                            const EdgeInsets
                                .only(
                          bottom: 14,
                        ),

                        padding:
                            const EdgeInsets
                                .all(18),

                        decoration:
                            BoxDecoration(
                          color: bgCard,

                          borderRadius:
                              BorderRadius
                                  .circular(
                            18,
                          ),
                        ),

                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,

                          children: [

                            Text(
                              krs[
                                  'namaMahasiswa'],

                              style:
                                  const TextStyle(
                                color: Colors
                                    .white,
                                fontSize: 16,
                                fontWeight:
                                    FontWeight
                                        .w700,
                              ),
                            ),

                            const SizedBox(
                              height: 8,
                            ),

                            Text(
                              '${krs['namaMk']} - Kelas ${krs['namaKelas']}',

                              style:
                                  const TextStyle(
                                color: Colors
                                    .white70,
                              ),
                            ),

                            const SizedBox(
                              height: 14,
                            ),

                            Row(
                              children: [

                                Expanded(
                                  child:
                                      ElevatedButton(
                                    onPressed:
                                        () =>
                                            setujuiKrs(
                                      krs,
                                    ),

                                    style:
                                        ElevatedButton
                                            .styleFrom(
                                      backgroundColor:
                                          teal,
                                    ),

                                    child:
                                        const Text(
                                      'Setujui',
                                    ),
                                  ),
                                ),

                                const SizedBox(
                                  width: 10,
                                ),

                                Expanded(
                                  child:
                                      ElevatedButton(
                                    onPressed:
                                        () =>
                                            tolakKrs(
                                      krs,
                                    ),

                                    style:
                                        ElevatedButton
                                            .styleFrom(
                                      backgroundColor:
                                          Colors
                                              .red,
                                    ),

                                    child:
                                        const Text(
                                      'Tolak',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  const SizedBox(
                    height: 24,
                  ),

                  Container(
                    decoration:
                        BoxDecoration(
                      color: bgCard,

                      borderRadius:
                          BorderRadius
                              .circular(
                        20,
                      ),
                    ),

                    child: Material(
                      color:
                          Colors.transparent,

                      child: InkWell(
                        borderRadius:
                            BorderRadius
                                .circular(
                          20,
                        ),

                        onTap: () {

                          Navigator.push(
                            context,

                            MaterialPageRoute(
                              builder: (_) =>
                                  InputNilaiDosenScreen(
                                kodeProdi:
                                    widget
                                        .kodeProdi,
                              ),
                            ),
                          );
                        },

                        child: Padding(
                          padding:
                              const EdgeInsets
                                  .all(20),

                          child: Row(
                            children: [

                              Container(
                                width: 54,
                                height: 54,

                                decoration:
                                    BoxDecoration(
                                  gradient:
                                      const LinearGradient(
                                    colors: [
                                      gold,
                                      Color(
                                        0xFFFF9A3C,
                                      ),
                                    ],
                                  ),

                                  borderRadius:
                                      BorderRadius.circular(
                                    16,
                                  ),
                                ),

                                child:
                                    const Icon(
                                  Icons
                                      .grade_rounded,
                                  color: Colors
                                      .white,
                                ),
                              ),

                              const SizedBox(
                                width: 16,
                              ),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment
                                          .start,

                                  children: [

                                    const Text(
                                      'Input Nilai Mahasiswa',

                                      style:
                                          TextStyle(
                                        color: Colors
                                            .white,

                                        fontSize:
                                            16,

                                        fontWeight:
                                            FontWeight
                                                .w700,
                                      ),
                                    ),

                                    const SizedBox(
                                      height: 4,
                                    ),

                                    Text(
                                      'Input nilai mahasiswa yang sudah disetujui',

                                      style:
                                          TextStyle(
                                        color: Colors
                                            .white
                                            .withValues(
                                          alpha:
                                              0.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}