import 'package:flutter/material.dart';
import '../../service/auth_service.dart';

import '../admin/admin_universitas_screen.dart';
import '../admin/admin_prodi_screen.dart';
import '../dosen/dosen_screen.dart';
import '../mahasiswa/krs_khs_mahasiswa_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final username = TextEditingController();
  final password = TextEditingController();
  bool _obscurePassword = true;
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    username.dispose();
    password.dispose();
    super.dispose();
  }

  void login() {
    final user = AuthService.login(username.text, password.text);

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Username atau password salah')),
      );
      return;
    }

    if (user['role'] == 'admin_univ') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AdminUniversitasScreen()),
      );
    } else if (user['role'] == 'admin_prodi') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => AdminProdiScreen(kodeProdi: user['kodeProdi']!),
        ),
      );
    } else if (user['role'] == 'dosen') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => DosenScreen(
            kodeProdi: user['kodeProdi']!,
            namaDosen: user['nama']!,
          ),
        ),
      );
    } else if (user['role'] == 'mahasiswa') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => KrsKhsMahasiswaScreen(
            nim: user['nim']!,
            kodeProdi: user['kodeProdi']!,
            namaMahasiswa: user['nama']!,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Palet warna 
    const Color bgDeep    = Color(0xFF050D1A);
    const Color cardBg    = Color(0xFF0F1E35);
    const Color borderCol = Color(0xFF1C3352);
    const Color gold      = Color(0xFFD4A843);
    const Color goldLight = Color(0xFFF0C96A);
    const Color accent    = Color(0xFF4A90D9);
    const Color textPrim  = Color(0xFFEAF0FA);
    const Color textSec   = Color(0xFF6E8BAE);
    const Color fieldBg   = Color(0xFF091524);

    return Scaffold(
      backgroundColor: bgDeep,
      body: Stack(
        children: [
          // ── Background layers ──
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF07101E), Color(0xFF050D1A), Color(0xFF030810)],
              ),
            ),
          ),

          // Dekorasi lingkaran besar kiri atas
          Positioned(
            top: -120, left: -120,
            child: Container(
              width: 400, height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    gold.withValues(alpha: 0.07),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Dekorasi lingkaran kanan bawah
          Positioned(
            bottom: -150, right: -100,
            child: Container(
              width: 500, height: 500,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    accent.withValues(alpha: 0.06),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Garis horizontal dekoratif atas
          Positioned(
            top: 0, left: 0, right: 0,
            child: Container(
              height: 2,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.transparent, gold, Colors.transparent],
                ),
              ),
            ),
          ),

          // ── Konten utama ──
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
              child: FadeTransition(
                opacity: _fadeAnim,
                child: SlideTransition(
                  position: _slideAnim,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [

                      // ── Logo & Header ──
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: cardBg,
                          border: Border.all(color: gold.withValues(alpha: 0.4), width: 1.5),
                          boxShadow: [
                            BoxShadow(
                              color: gold.withValues(alpha: 0.15),
                              blurRadius: 30,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.account_balance_rounded,
                          size: 52,
                          color: gold,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Nama universitas
                      Text(
                        'UNIVERSITAS NUSA CENDANA',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: textSec,
                          letterSpacing: 3,
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Nama sistem
                      ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          colors: [goldLight, gold],
                        ).createShader(bounds),
                        child: const Text(
                          'SIADIKNONA',
                          style: TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: 4,
                          ),
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        'Sistem Akademik Digital Kampus',
                        style: TextStyle(
                          fontSize: 12,
                          color: textSec,
                          letterSpacing: 1.5,
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Garis pemisah dekoratif
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 40, height: 1,
                            color: gold.withValues(alpha: 0.3),
                          ),
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 8),
                            width: 6, height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: gold.withValues(alpha: 0.6),
                            ),
                          ),
                          Container(
                            width: 40, height: 1,
                            color: gold.withValues(alpha: 0.3),
                          ),
                        ],
                      ),

                      const SizedBox(height: 36),

                      // ── Card Login ──
                      Container(
                        width: 420,
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: borderCol, width: 1),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.5),
                              blurRadius: 40,
                              offset: const Offset(0, 20),
                            ),
                            BoxShadow(
                              color: gold.withValues(alpha: 0.04),
                              blurRadius: 60,
                              spreadRadius: 10,
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            // Header card
                            Row(
                              children: [
                                Container(
                                  width: 4, height: 28,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(4),
                                    gradient: const LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [goldLight, gold],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Selamat Datang',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                        color: textPrim,
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                                    Text(
                                      'Masuk ke portal akademik Anda',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: textSec,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),

                            const SizedBox(height: 28),

                            // Divider tipis
                            Container(height: 1, color: borderCol),

                            const SizedBox(height: 28),

                            // Label Username
                            Text(
                              'USERNAME',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: textSec,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: 8),

                            // Field Username
                            TextField(
                              controller: username,
                              style: TextStyle(color: textPrim, fontSize: 14),
                              decoration: InputDecoration(
                                hintText: 'Masukkan username',
                                hintStyle: TextStyle(color: textSec.withValues(alpha: 0.6), fontSize: 13),
                                prefixIcon: Icon(Icons.person_outline_rounded, color: accent.withValues(alpha: 0.7), size: 20),
                                filled: true,
                                fillColor: fieldBg,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: borderCol),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: borderCol),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: gold.withValues(alpha: 0.6), width: 1.5),
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            // Label Password
                            Text(
                              'PASSWORD',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: textSec,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: 8),

                            // Field Password
                            TextField(
                              controller: password,
                              obscureText: _obscurePassword,
                              style: TextStyle(color: textPrim, fontSize: 14),
                              decoration: InputDecoration(
                                hintText: 'Masukkan password',
                                hintStyle: TextStyle(color: textSec.withValues(alpha: 0.6), fontSize: 13),
                                prefixIcon: Icon(Icons.lock_outline_rounded, color: accent.withValues(alpha: 0.7), size: 20),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    color: textSec,
                                    size: 20,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
                                ),
                                filled: true,
                                fillColor: fieldBg,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: borderCol),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: borderCol),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: gold.withValues(alpha: 0.6), width: 1.5),
                                ),
                              ),
                            ),

                            const SizedBox(height: 30),

                            // Tombol Masuk
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton(
                                onPressed: login,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  padding: EdgeInsets.zero,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Ink(
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [Color(0xFFB8860B), Color(0xFFD4A843), Color(0xFFF0C96A)],
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: gold.withValues(alpha: 0.3),
                                        blurRadius: 16,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: Container(
                                    alignment: Alignment.center,
                                    child: const Text(
                                      'MASUK',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF050D1A),
                                        letterSpacing: 3,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            // Info role
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.06),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: accent.withValues(alpha: 0.15)),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.info_outline_rounded, color: accent.withValues(alpha: 0.7), size: 15),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Tersedia untuk Admin, Dosen, dan Mahasiswa',
                                      style: TextStyle(
                                        color: textSec,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Footer
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.location_on_rounded, color: textSec.withValues(alpha: 0.5), size: 13),
                          const SizedBox(width: 5),
                          Text(
                            'Kupang, Nusa Tenggara Timur  ·  © 2026 UNDANA',
                            style: TextStyle(
                              fontSize: 11,
                              color: textSec.withValues(alpha: 0.5),
                              letterSpacing: 0.5,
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
        ],
      ),
    );
  }
}