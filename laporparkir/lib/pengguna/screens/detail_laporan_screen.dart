import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart'; // IMPORT URL LAUNCHER
import 'package:laporparkir/admin/screens/admin_chat_screen.dart';
import '../models/laporan_model.dart';
import '../services/laporan_service.dart';

class DetailLaporanScreen extends StatelessWidget {
  final LaporanModel laporan;
  final LaporanService _laporanService = LaporanService();

  DetailLaporanScreen({super.key, required this.laporan});

  Future<void> _toggleFavorite(BuildContext context) async {
    if (laporan.id != null) {
      try {
        await _laporanService.toggleFavorite(laporan.id!, laporan.isFavorite);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal memperbarui status favorit.')));
      }
    }
  }

  String _getBulanIndo(int bulan) {
    const daftarBulan = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
    return daftarBulan[bulan - 1];
  }

  // --- FUNGSI BUKA GOOGLE MAPS ---
  Future<void> _bukaGoogleMaps(BuildContext context, String? lat, String? lng) async {
    if (lat == null || lng == null || lat == '-' || lng == '-') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Koordinat lokasi tidak valid/kosong.')),
      );
      return;
    }

    final String googleMapsUrl = 'https://www.google.com/maps/search/?api=1&query=$lat,$lng';
    final Uri url = Uri.parse(googleMapsUrl);
    
    try {
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Tidak dapat membuka Google Maps.')),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error membuka maps: $e')),
        );
      }
    }
  }

  // --- FUNGSI WARNA DINAMIS ---
  Color _getStatusBgColor(String status, bool isDark) {
    if (status == 'Selesai') return isDark ? Colors.green.withOpacity(0.2) : Colors.green.shade100;
    if (status == 'Diproses') return isDark ? Colors.purple.withOpacity(0.2) : Colors.purple.shade100;
    if (status == 'Ditolak') return isDark ? Colors.red.withOpacity(0.2) : Colors.red.shade100;
    return isDark ? Colors.orange.withOpacity(0.2) : Colors.orange.shade100; // Default Menunggu
  }

  Color _getStatusTextColor(String status, bool isDark) {
    if (status == 'Selesai') return isDark ? Colors.green.shade300 : Colors.green.shade800;
    if (status == 'Diproses') return isDark ? Colors.purple.shade300 : Colors.purple.shade800;
    if (status == 'Ditolak') return isDark ? Colors.red.shade300 : Colors.red.shade800;
    return isDark ? Colors.orange.shade300 : Colors.orange.shade800; // Default Menunggu
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final dividerColor = isDark ? Colors.grey.shade800 : const Color(0xFFEEEEEE);

    String formattedDate = '-';
    String formattedTime = '';
    if (laporan.createdAt != null) {
      formattedDate = "${laporan.createdAt!.day} ${_getBulanIndo(laporan.createdAt!.month)} ${laporan.createdAt!.year}";
      formattedTime = "${laporan.createdAt!.hour.toString().padLeft(2, '0')}:${laporan.createdAt!.minute.toString().padLeft(2, '0')}";
    }

    String currentStatus = laporan.status ?? 'Menunggu';

    return Scaffold(
      backgroundColor: bgColor,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                (laporan.fotoBuktiUrl != null && laporan.fotoBuktiUrl!.isNotEmpty)
                  ? Image.memory(base64Decode(laporan.fotoBuktiUrl!), height: 300, width: double.infinity, fit: BoxFit.cover, errorBuilder: (ctx, err, stack) => Container(height: 300, color: isDark ? Colors.grey.shade800 : Colors.grey.shade300, child: const Center(child: Icon(Icons.broken_image, size: 50))))
                  : Image.asset('assets/images/parkirliar1.jpg', height: 300, width: double.infinity, fit: BoxFit.cover),
                
                Container(height: 300, decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black.withOpacity(0.5), Colors.transparent, Colors.black.withOpacity(0.5)]))),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CircleAvatar(backgroundColor: Colors.black45, child: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context))),
                        CircleAvatar(backgroundColor: Colors.black45, child: IconButton(icon: const Icon(Icons.share, color: Colors.white), onPressed: () {})),
                      ],
                    ),
                  ),
                ),
                
                // --- BADGE STATUS DINAMIS ---
                Positioned(
                  bottom: 30, left: 20,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getStatusBgColor(currentStatus, isDark), 
                      borderRadius: BorderRadius.circular(20)
                    ),
                    child: Text(
                      'Status: $currentStatus', 
                      style: TextStyle(color: _getStatusTextColor(currentStatus, isDark), fontWeight: FontWeight.bold, fontSize: 12)
                    ),
                  ),
                ),

                Positioned(
                  bottom: 25, right: 20,
                  child: StreamBuilder<DocumentSnapshot>(
                    stream: _laporanService.getLaporanByIdStream(laporan.id!),
                    builder: (context, snapshot) {
                      bool isFav = laporan.isFavorite;
                      if (snapshot.hasData && snapshot.data!.data() != null) isFav = snapshot.data!.get('isFavorite') ?? false;
                      return GestureDetector(
                        onTap: () => _toggleFavorite(context),
                        child: CircleAvatar(backgroundColor: Colors.black45, child: Icon(isFav ? Icons.favorite : Icons.favorite_border, color: isFav ? Colors.red : Colors.white)),
                      );
                    }
                  ),
                )
              ],
            ),
            Container(
              transform: Matrix4.translationValues(0.0, -20.0, 0.0),
              decoration: BoxDecoration(color: cardColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(laporan.judul ?? 'Tanpa Judul', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: textColor)),
                  const SizedBox(height: 10),
                  Row(children: [const Icon(Icons.access_time, size: 16, color: Colors.grey), const SizedBox(width: 5), Text(formattedDate, style: const TextStyle(color: Colors.grey, fontSize: 12))]),
                  const SizedBox(height: 15),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), 
                    decoration: BoxDecoration(color: isDark ? Colors.grey.shade800 : Colors.grey.shade200, borderRadius: BorderRadius.circular(20)), 
                    child: Text('Kategori: ${laporan.kategori ?? '-'}', style: TextStyle(color: isDark ? Colors.grey.shade300 : Colors.grey.shade800, fontSize: 12))
                  ),
                  Divider(height: 40, thickness: 1, color: dividerColor),
                  Text('Deskripsi Laporan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor)),
                  const SizedBox(height: 10),
                  Text(laporan.deskripsi ?? '-', style: TextStyle(color: textColor, height: 1.5)),
                  Divider(height: 40, thickness: 1, color: dividerColor),
                  Text('Lokasi Kejadian', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor)),
                  const SizedBox(height: 10),
                  
                  // --- BAGIAN LOKASI DIBUNGKUS GESTUREDETECTOR ---
                  GestureDetector(
                    onTap: () => _bukaGoogleMaps(context, laporan.latitude, laporan.longitude),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.location_on_outlined, color: Colors.redAccent, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(laporan.alamatLokasi ?? '-', style: TextStyle(fontWeight: FontWeight.w500, color: textColor)),
                              const SizedBox(height: 2),
                              // DIKEMBALIKAN KE STYLE AWAL TANPA MENGUBAH WARNA/FONT
                              Text('Lat: ${laporan.latitude ?? '-'}, Lng: ${laporan.longitude ?? '-'}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  Divider(height: 40, thickness: 1, color: dividerColor),
                  
                  Text('Riwayat Tindak Lanjut', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor)),
                  const SizedBox(height: 20),
                  
                  // --- TIMELINE RIWAYAT DINAMIS ---
                  _buildTimeline(currentStatus, formattedDate, formattedTime, isDark),
                  
                  const SizedBox(height: 20),
                ],
              ),
            )
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        decoration: BoxDecoration(color: cardColor, boxShadow: [BoxShadow(color: isDark ? Colors.black54 : Colors.grey.withOpacity(0.2), blurRadius: 10, spreadRadius: 1, offset: const Offset(0, -3))]),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: StreamBuilder<DocumentSnapshot>(
                  stream: _laporanService.getLaporanByIdStream(laporan.id!),
                  builder: (context, snapshot) {
                    bool isFav = laporan.isFavorite;
                    if (snapshot.hasData && snapshot.data!.data() != null) isFav = snapshot.data!.get('isFavorite') ?? false;
                    return OutlinedButton.icon(
                      onPressed: () => _toggleFavorite(context),
                      icon: Icon(isFav ? Icons.favorite : Icons.favorite_border, color: isFav ? Colors.red : Colors.blueAccent),
                      label: Text(isFav ? 'Tersimpan' : 'Favorit', style: TextStyle(color: isFav ? Colors.red : Colors.blueAccent, fontWeight: FontWeight.bold)),
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), side: BorderSide(color: isFav ? Colors.red : Colors.blueAccent), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                    );
                  }
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => ChatScreen(
                      laporanId: laporan.id!, 
                      namaLawanBicara: 'Admin ParkirLapor',
                      roleAnda: 'Pelapor',
                    )));
                  },
                  icon: const Icon(Icons.chat_bubble_outline, color: Colors.white),
                  label: const Text('Chat Admin', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), elevation: 0),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- LOGIKA TIMELINE DINAMIS DENGAN TEMA ---
  Widget _buildTimeline(String status, String date, String time, bool isDark) {
    List<Widget> timelineItems = [];
    bool step1Done = true; 

    timelineItems.add(_buildTimelineNode(
      title: 'Laporan Diterima', 
      desc: 'Laporan telah masuk ke sistem dan menunggu verifikasi.', 
      date: date, time: time, 
      isActive: status == 'Menunggu', 
      isDone: step1Done, 
      isLast: status == 'Menunggu',
      isDark: isDark
    ));

    if (status == 'Diproses' || status == 'Selesai') {
      timelineItems.add(_buildTimelineNode(
        title: 'Sedang Diproses', 
        desc: 'Laporan sedang ditinjau dan ditangani oleh petugas.', 
        date: date, time: time, 
        isActive: status == 'Diproses', 
        isDone: status == 'Selesai', 
        isLast: status == 'Diproses',
        isDark: isDark
      ));
    }

    if (status == 'Selesai') {
      timelineItems.add(_buildTimelineNode(
        title: 'Selesai', 
        desc: 'Tindak lanjut selesai. Terima kasih atas laporannya!', 
        date: date, time: time, 
        isActive: true, 
        isDone: true, 
        isLast: true,
        iconColor: Colors.green,
        isDark: isDark
      ));
    }

    if (status == 'Ditolak') {
      timelineItems.add(_buildTimelineNode(
        title: 'Laporan Ditolak', 
        desc: 'Laporan tidak valid atau tidak memenuhi syarat.', 
        date: date, time: time, 
        isActive: true, 
        isDone: false, 
        isLast: true,
        iconColor: Colors.red,
        isDark: isDark
      ));
    }

    return Column(children: timelineItems);
  }

  Widget _buildTimelineNode({required String title, required String desc, required String date, required String time, required bool isActive, required bool isDone, required bool isLast, Color iconColor = Colors.blueAccent, required bool isDark}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 18, height: 18, 
              decoration: BoxDecoration(
                shape: BoxShape.circle, 
                color: isDone || isActive ? iconColor : (isDark ? const Color(0xFF1E1E1E) : Colors.white),
                border: Border.all(color: isActive || isDone ? iconColor : (isDark ? Colors.grey.shade600 : Colors.grey.shade400), width: 2)
              ),
              child: isDone ? const Icon(Icons.check, size: 12, color: Colors.white) : null,
            ),
            if (!isLast) Container(width: 2, height: 50, color: isDone ? iconColor : (isDark ? Colors.grey.shade800 : Colors.grey.shade300)),
          ],
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: isActive ? (isDark ? Colors.white : Colors.black87) : Colors.grey.shade600)),
                const SizedBox(height: 4),
                Text('$date, $time', style: const TextStyle(color: Colors.grey, fontSize: 11)),
                const SizedBox(height: 8),
                if (isActive)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: isDark ? Colors.grey.shade800 : Colors.grey.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: isDark ? Colors.grey.shade700 : Colors.grey.shade200)),
                    child: Text(desc, style: TextStyle(color: isDark ? Colors.grey.shade300 : Colors.grey.shade700, fontSize: 13)),
                  )
              ],
            ),
          ),
        )
      ],
    );
  }
}