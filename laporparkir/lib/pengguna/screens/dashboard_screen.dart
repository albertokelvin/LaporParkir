import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/laporan_model.dart';
import '../services/laporan_service.dart';
import 'detail_laporan_screen.dart';
import '../../auth/services/auth_service.dart';
import '../../auth/models/pengguna_model.dart';

class DashboardScreen extends StatelessWidget {
  DashboardScreen({super.key});

  final LaporanService _laporanService = LaporanService();
  final AuthService _authService = AuthService();

  String _getBulanIndo(int bulan) {
    const daftarBulan = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
    return daftarBulan[bulan - 1];
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color textColor = isDark ? Colors.white : Colors.black87;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                _buildBlueHeader(),
                Positioned(top: 100, left: 20, right: 20, child: _buildStatsCard(context)),
              ],
            ),
            const SizedBox(height: 80),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: _buildBanner(context)),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Laporan Publik Terbaru', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
                  TextButton(onPressed: () {}, child: const Text('Lihat Semua', style: TextStyle(color: Colors.blueAccent)))
                ],
              ),
            ),
            
            StreamBuilder<QuerySnapshot>(
              stream: _laporanService.getAllLaporanStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: Padding(padding: EdgeInsets.all(20.0), child: CircularProgressIndicator()));
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return Center(child: Padding(padding: const EdgeInsets.all(20.0), child: Text('Belum ada laporan publik.', style: TextStyle(color: textColor))));

                // --- LOGIKA DIUBAH: AMBIL SEMUA DATA (TANPA FILTER) ---
                final semuaLaporan = snapshot.data!.docs.toList();

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: semuaLaporan.length > 5 ? 5 : semuaLaporan.length, 
                  itemBuilder: (context, index) {
                    final laporan = LaporanModel.fromFirestore(semuaLaporan[index]);
                    
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 15),
                      child: _buildReportCard(context, laporan),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  String _getGreeting() {
    var hour = DateTime.now().hour;
    if (hour >= 6 && hour < 10) return 'Selamat pagi,';
    else if (hour >= 10 && hour < 14) return 'Selamat siang,';
    else if (hour >= 14 && hour < 18) return 'Selamat sore,';
    else return 'Selamat malam,';
  }

  Widget _buildBlueHeader() {
    return Container(
      height: 180, width: double.infinity,
      decoration: const BoxDecoration(color: Colors.blueAccent, borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30))),
      padding: const EdgeInsets.only(top: 40, left: 20, right: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          StreamBuilder<DocumentSnapshot>(
            stream: _authService.getCurrentUserStream(),
            builder: (context, snapshot) {
              String namaLengkap = 'Pengguna';
              String fotoUrl = '';

              if (snapshot.hasData && snapshot.data!.exists) {
                final pengguna = PenggunaModel.fromFirestore(snapshot.data!);
                namaLengkap = pengguna.namaLengkap ?? 'Pengguna';
                fotoUrl = pengguna.fotoUrl ?? '';
              }

              ImageProvider imageProvider;
              if (fotoUrl.isNotEmpty) {
                imageProvider = MemoryImage(base64Decode(fotoUrl));
              } else {
                String encodedName = Uri.encodeComponent(namaLengkap);
                imageProvider = NetworkImage('https://ui-avatars.com/api/?name=$encodedName&background=0D8ABC&color=fff&size=150');
              }

              return Row(
                children: [
                  CircleAvatar(radius: 25, backgroundColor: Colors.grey.shade300, backgroundImage: imageProvider),
                  const SizedBox(width: 15),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_getGreeting(), style: const TextStyle(color: Colors.white70, fontSize: 14)),
                      Text(namaLengkap, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              );
            }
          ),
          Container(decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle), child: IconButton(icon: const Icon(Icons.notifications_none, color: Colors.white), onPressed: () {}))
        ],
      ),
    );
  }

  Widget _buildStatsCard(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return StreamBuilder<QuerySnapshot>(
      stream: _laporanService.getAllLaporanStream(),
      builder: (context, snapshot) {
        int total = 0;
        int diproses = 0;
        int selesai = 0;

        if (snapshot.hasData) {
          final currentUserId = FirebaseAuth.instance.currentUser?.uid;
          
          for (var doc in snapshot.data!.docs) {
            final data = doc.data() as Map<String, dynamic>;
            if (data['pelaporId'] == currentUserId) {
              total++;
              if (data['status'] == 'Diproses') {
                diproses++;
              } else if (data['status'] == 'Selesai') {
                selesai++;
              }
            }
          }
        }

        return Card(
          elevation: 4, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: _buildStatItem(Icons.insert_drive_file, isDark ? Colors.blue.shade300 : Colors.blue, total.toString(), 'Laporan Dibuat', isDark)),
                Expanded(child: _buildStatItem(Icons.access_time, isDark ? Colors.orange.shade300 : Colors.orange, diproses.toString(), 'Diproses', isDark)),
                Expanded(child: _buildStatItem(Icons.check_circle_outline, isDark ? Colors.green.shade300 : Colors.green, selesai.toString(), 'Selesai', isDark)),
              ],
            ),
          ),
        );
      }
    );
  }

  Widget _buildStatItem(IconData icon, Color iconColor, String count, String label, bool isDark) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: iconColor.withOpacity(0.1), shape: BoxShape.circle), child: Icon(icon, color: iconColor)),
        const SizedBox(height: 8),
        Text(count, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _buildBanner(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bannerBg = isDark ? Colors.blue.withOpacity(0.1) : Colors.blue.shade50;
    final Color bannerBorder = isDark ? Colors.blue.withOpacity(0.2) : Colors.blue.shade100;
    final Color titleColor = isDark ? Colors.blue.shade200 : Colors.blue.shade800;
    final Color subtitleColor = isDark ? Colors.blue.shade100 : Colors.blue.shade600;

    return Container(
      padding: const EdgeInsets.all(15), 
      decoration: BoxDecoration(color: bannerBg, borderRadius: BorderRadius.circular(15), border: Border.all(color: bannerBorder)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Kenapa Parkir Liar Berbahaya?', style: TextStyle(color: titleColor, fontWeight: FontWeight.bold)), const SizedBox(height: 5), Text('Baca dampak parkir sembarangan bagi fasilitas umum.', style: TextStyle(color: subtitleColor, fontSize: 12))])),
          Icon(Icons.chevron_right, color: titleColor),
        ],
      ),
    );
  }

  Widget _buildReportCard(BuildContext context, LaporanModel laporan) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    
    String formattedDate = '-';
    if (laporan.createdAt != null) formattedDate = "${laporan.createdAt!.day} ${_getBulanIndo(laporan.createdAt!.month)} ${laporan.createdAt!.year}";

    Color statusBg = isDark ? Colors.orange.withOpacity(0.2) : Colors.orange.shade100;
    Color statusText = isDark ? Colors.orange.shade300 : Colors.orange.shade800;
    if (laporan.status == 'Diproses') { 
      statusBg = isDark ? Colors.purple.withOpacity(0.2) : Colors.purple.shade100; 
      statusText = isDark ? Colors.purple.shade300 : Colors.purple.shade800; 
    }
    else if (laporan.status == 'Selesai') { 
      statusBg = isDark ? Colors.green.withOpacity(0.2) : Colors.green.shade100; 
      statusText = isDark ? Colors.green.shade300 : Colors.green.shade800; 
    }
    else if (laporan.status == 'Ditolak') { 
      statusBg = isDark ? Colors.red.withOpacity(0.2) : Colors.red.shade100; 
      statusText = isDark ? Colors.red.shade300 : Colors.red.shade800; 
    }

    final Color titleColor = isDark ? Colors.white : Colors.black87;

    return Card(
      elevation: 2, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), clipBehavior: Clip.antiAlias, 
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => DetailLaporanScreen(laporan: laporan))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                (laporan.fotoBuktiUrl != null && laporan.fotoBuktiUrl!.isNotEmpty)
                  ? Image.memory(base64Decode(laporan.fotoBuktiUrl!), height: 150, width: double.infinity, fit: BoxFit.cover, errorBuilder: (ctx, err, stack) => Container(height: 150, color: isDark ? Colors.grey.shade800 : Colors.grey.shade300))
                  : Image.asset('assets/images/parkirliar1.jpg', height: 150, width: double.infinity, fit: BoxFit.cover),
                
                Positioned(
                  top: 10, right: 10, 
                  child: Container(
                    padding: const EdgeInsets.all(6), 
                    decoration: BoxDecoration(color: isDark ? const Color(0xFF1E1E1E) : Colors.white, shape: BoxShape.circle), 
                    child: Icon(Icons.favorite, color: laporan.isFavorite ? Colors.red : Colors.grey, size: 18)
                  )
                )
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(15.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text(laporan.judul ?? 'Tanpa Judul', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: titleColor), maxLines: 1, overflow: TextOverflow.ellipsis)),
                      Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: statusBg, borderRadius: BorderRadius.circular(8)), child: Text(laporan.status ?? 'Menunggu', style: TextStyle(color: statusText, fontSize: 10, fontWeight: FontWeight.bold)))
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(children: [const Icon(Icons.location_on_outlined, size: 16, color: Colors.grey), const SizedBox(width: 5), Expanded(child: Text(laporan.alamatLokasi ?? '-', style: const TextStyle(color: Colors.grey, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis))]),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(children: [const Icon(Icons.access_time, size: 16, color: Colors.grey), const SizedBox(width: 5), Text(formattedDate, style: const TextStyle(color: Colors.grey, fontSize: 12))]),
                      // Tambahan Info Pelapor
                      Text('Oleh: ${laporan.namaPelapor ?? 'Anonim'}', style: TextStyle(color: isDark ? Colors.blue.shade300 : Colors.blue.shade700, fontSize: 11, fontWeight: FontWeight.w600)),
                    ]
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}