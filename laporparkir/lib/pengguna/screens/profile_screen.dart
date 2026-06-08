import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../auth/services/auth_service.dart';
import 'package:laporparkir/auth/models/pengguna_model.dart';
import 'ganti_password_screen.dart';
import 'kebijakan_privasi_screen.dart';
import 'pusat_bantuan_screen.dart';
import 'edit_profile_screen.dart';
import 'package:laporparkir/auth/screen/login_screen.dart';

// WAJIB IMPORT file main.dart untuk memanggil themeNotifier
import '../../main.dart'; 

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  final AuthService _authService = AuthService();

  Future<void> _logout() async {
    await _authService.logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Deteksi Tema Global
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    // Warna Background dan Card
    final Color bgColor = isDarkMode ? const Color(0xFF121212) : const Color(0xFFF8F9FA);
    final Color cardColor = isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;
    final Color borderColor = isDarkMode ? Colors.grey.shade800 : Colors.grey.shade200;
    final Color textColor = isDarkMode ? Colors.white : Colors.black87;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot>(
          stream: _authService.getCurrentUserStream(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError || !snapshot.hasData || !snapshot.data!.exists) {
              return Center(child: Text('Data pengguna tidak ditemukan.', style: TextStyle(color: textColor)));
            }

            final pengguna = PenggunaModel.fromFirestore(snapshot.data!);

            final ImageProvider fotoTampil = (pengguna.fotoUrl != null && pengguna.fotoUrl!.isNotEmpty)
                ? MemoryImage(base64Decode(pengguna.fotoUrl!)) 
                : NetworkImage('https://ui-avatars.com/api/?name=${Uri.encodeComponent(pengguna.namaLengkap ?? 'User')}');

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.grey.shade300,
                        backgroundImage: fotoTampil,
                      ),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(color: Colors.blueAccent, shape: BoxShape.circle),
                        child: const Icon(Icons.person, color: Colors.white, size: 18),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  Text(
                    pengguna.namaLengkap ?? 'Pengguna',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: textColor),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    pengguna.email ?? '-',
                    style: TextStyle(color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600, fontSize: 14),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                    decoration: BoxDecoration(color: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade200, borderRadius: BorderRadius.circular(20)),
                    child: Text(
                      pengguna.nomorTelepon ?? '-',
                      style: TextStyle(color: isDarkMode ? Colors.white70 : Colors.grey.shade700, fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 30),

                  _buildSectionTitle('AKUN'),
                  const SizedBox(height: 10),
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: BorderSide(color: borderColor)),
                    color: cardColor,
                    child: Column(
                      children: [
                        _buildMenuItem(Icons.person_outline, 'Edit Profil', onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => EditProfileScreen(pengguna: pengguna)));
                        }),
                        Divider(height: 1, indent: 60, color: borderColor),
                        _buildMenuItem(Icons.lock_outline, 'Ganti Password', onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const GantiPasswordScreen()));
                        }),
                        Divider(height: 1, indent: 60, color: borderColor),
                        _buildMenuItem(Icons.notifications_none, 'Notifikasi', onTap: () {}),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),

                  _buildSectionTitle('PENGATURAN & BANTUAN'),
                  const SizedBox(height: 10),
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: BorderSide(color: borderColor)),
                    color: cardColor,
                    child: Column(
                      children: [
                        // =========================================================
                        // REFORMASI TOMBOL SWITCH ON/OFF MENJADI CUSTOM ANIMATED
                        // =========================================================
                        _buildMenuItem(
                          Icons.dark_mode_outlined, 
                          'Mode Gelap',
                          trailing: GestureDetector(
                            onTap: () {
                              // Membalikkan status tema global saat diklik
                              themeNotifier.value = isDarkMode ? ThemeMode.light : ThemeMode.dark;
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 48,
                              height: 26,
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(13),
                                // Biru jika menyala, Abu-abu jika mati
                                color: isDarkMode ? Colors.blueAccent : Colors.grey.shade300, 
                              ),
                              child: AnimatedAlign(
                                duration: const Duration(milliseconds: 200),
                                // Geser kanan jika gelap (On), geser kiri jika terang (Off)
                                alignment: isDarkMode ? Alignment.centerRight : Alignment.centerLeft,
                                child: Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white, // Bola geser warna putih bersih bersih
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.15),
                                        blurRadius: 3,
                                        offset: const Offset(0, 1),
                                      )
                                    ]
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Divider(height: 1, indent: 60, color: borderColor),
                        _buildMenuItem(Icons.shield_outlined, 'Kebijakan Privasi', onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const KebijakanPrivasiScreen()));
                        }),
                        Divider(height: 1, indent: 60, color: borderColor),
                        _buildMenuItem(Icons.help_outline, 'Pusat Bantuan', onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const PusatBantuanScreen()));
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),

                  InkWell(
                    onTap: _logout,
                    borderRadius: BorderRadius.circular(15),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      decoration: BoxDecoration(color: isDarkMode ? Colors.red.withOpacity(0.1) : Colors.red.shade50, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.red.withOpacity(0.3))),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.logout, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Keluar Akun', style: TextStyle(color: Colors.red, fontSize: 16, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            );
          }
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 5),
        child: Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, {Widget? trailing, VoidCallback? onTap}) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Kalibrasi warna murni abu-abu tegas agar tidak menghilang
    final Color iconBgCol = isDark ? Colors.grey.shade800 : Colors.grey.shade200;
    final Color iconCol = isDark ? Colors.grey.shade300 : Colors.grey.shade700;
    final Color textCol = isDark ? Colors.white : Colors.black87;

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: CircleAvatar(
        backgroundColor: iconBgCol,
        radius: 18,
        child: Icon(icon, color: iconCol, size: 20),
      ),
      title: Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: textCol)),
      trailing: trailing ?? const Icon(Icons.chevron_right, color: Colors.grey),
    );
  }
}