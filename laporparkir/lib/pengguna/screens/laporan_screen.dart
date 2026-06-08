import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'; // TAMBAHKAN IMPORT INI
import '../models/laporan_model.dart';
import '../services/laporan_service.dart';
import 'detail_laporan_screen.dart';
import 'edit_laporan_screen.dart'; 

class LaporanScreen extends StatefulWidget {
  const LaporanScreen({super.key});

  @override
  State<LaporanScreen> createState() => _LaporanScreenState();
}

class _LaporanScreenState extends State<LaporanScreen> {
  final LaporanService _laporanService = LaporanService();
  String selectedFilter = 'Semua';
  String searchQuery = '';

  String _getBulanIndo(int bulan) {
    const daftarBulan = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
    return daftarBulan[bulan - 1];
  }

  void _konfirmasiHapus(BuildContext context, String laporanId) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          title: Text('Hapus Laporan', style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black)),
          content: Text('Apakah Anda yakin ingin menghapus laporan ini? Data yang dihapus tidak dapat dikembalikan.', style: TextStyle(color: isDark ? Colors.grey.shade400 : Colors.black87)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(ctx); 
                try {
                  await _laporanService.deleteLaporan(laporanId);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Laporan berhasil dihapus'), backgroundColor: Colors.redAccent, behavior: SnackBarBehavior.floating));
                  }
                } catch (e) {
                  if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menghapus: $e')));
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
              child: const Text('Hapus', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color textColor = isDark ? Colors.white : Colors.black87;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: Text('Laporan Anda', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 22)),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey.shade800 : Colors.grey.shade200, 
                borderRadius: BorderRadius.circular(15)
              ),
              child: TextField(
                onChanged: (value) => setState(() => searchQuery = value),
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  icon: const Icon(Icons.search, color: Colors.grey), 
                  hintText: 'Cari laporan...', 
                  hintStyle: TextStyle(color: isDark ? Colors.grey.shade500 : Colors.grey), 
                  border: InputBorder.none
                ),
              ),
            ),
          ),
          
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              children: [
                _buildFilterChip('Semua'), const SizedBox(width: 10),
                _buildFilterChip('Menunggu'), const SizedBox(width: 10),
                _buildFilterChip('Diproses'), const SizedBox(width: 10),
                _buildFilterChip('Selesai'), const SizedBox(width: 10),
                _buildFilterChip('Ditolak'),
              ],
            ),
          ),
          
          Divider(thickness: 1, color: isDark ? Colors.grey.shade800 : const Color(0xFFEEEEEE), height: 10),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _laporanService.getAllLaporanStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return Center(child: Text('Belum ada laporan.', style: TextStyle(color: textColor)));

                // --- LOGIKA DIUBAH: FILTER HANYA MILIK USER YANG LOGIN ---
                final currentUserId = FirebaseAuth.instance.currentUser?.uid;
                
                final filteredDocs = snapshot.data!.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  
                  // Pastikan pelaporId cocok dengan UID user saat ini
                  final userMatch = data['pelaporId'] == currentUserId;
                  final statusMatch = selectedFilter == 'Semua' || data['status'] == selectedFilter;
                  final searchMatch = (data['judul'] ?? '').toString().toLowerCase().contains(searchQuery.toLowerCase());
                  
                  return userMatch && statusMatch && searchMatch;
                }).toList();

                if (filteredDocs.isEmpty) return Center(child: Text('Laporan Anda tidak ditemukan.', style: TextStyle(color: textColor)));

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  itemCount: filteredDocs.length,
                  itemBuilder: (context, index) {
                    final laporan = LaporanModel.fromFirestore(filteredDocs[index]);
                    String formattedDate = '-';
                    if (laporan.createdAt != null) {
                      formattedDate = "${laporan.createdAt!.day} ${_getBulanIndo(laporan.createdAt!.month)} ${laporan.createdAt!.year}";
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 15),
                      child: _buildReportCard(context: context, laporan: laporan, date: formattedDate),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final isSelected = selectedFilter == label;
    
    final Color unselectedBg = isDark ? Colors.grey.shade800 : Colors.grey.shade200;
    final Color unselectedText = isDark ? Colors.grey.shade300 : Colors.grey.shade700;

    return GestureDetector(
      onTap: () => setState(() => selectedFilter = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blueAccent : unselectedBg, 
          borderRadius: BorderRadius.circular(20)
        ),
        child: Text(
          label, 
          style: TextStyle(
            color: isSelected ? Colors.white : unselectedText, 
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal
          )
        ),
      ),
    );
  }

  Widget _buildReportCard({required BuildContext context, required LaporanModel laporan, required String date}) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    
    Color statusBg = isDark ? Colors.orange.withOpacity(0.2) : Colors.orange.shade100;
    Color statusText = isDark ? Colors.orange.shade300 : Colors.orange.shade800;
    
    if (laporan.status == 'Diproses') { 
      statusBg = isDark ? Colors.purple.withOpacity(0.2) : Colors.purple.shade100; 
      statusText = isDark ? Colors.purple.shade300 : Colors.purple.shade800; 
    } else if (laporan.status == 'Selesai') { 
      statusBg = isDark ? Colors.green.withOpacity(0.2) : Colors.green.shade100; 
      statusText = isDark ? Colors.green.shade300 : Colors.green.shade800; 
    } else if (laporan.status == 'Ditolak') { 
      statusBg = isDark ? Colors.red.withOpacity(0.2) : Colors.red.shade100; 
      statusText = isDark ? Colors.red.shade300 : Colors.red.shade800; 
    }

    final Color titleColor = isDark ? Colors.white : Colors.black87;

    return Card(
      elevation: 2, 
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), 
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => DetailLaporanScreen(laporan: laporan))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                (laporan.fotoBuktiUrl != null && laporan.fotoBuktiUrl!.isNotEmpty)
                  ? Image.memory(base64Decode(laporan.fotoBuktiUrl!), height: 140, width: double.infinity, fit: BoxFit.cover, errorBuilder: (ctx, err, stack) => Container(height: 140, color: isDark ? Colors.grey.shade800 : Colors.grey.shade300, child: const Center(child: Icon(Icons.image_not_supported, color: Colors.grey))))
                  : Image.asset('assets/images/parkirliar1.jpg', height: 140, width: double.infinity, fit: BoxFit.cover),
                
                Positioned(
                  top: 10, right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(20)
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min, 
                      children: [
                        CircleAvatar(radius: 4, backgroundColor: statusText), 
                        const SizedBox(width: 6), 
                        Text(laporan.status ?? 'Menunggu', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: titleColor))
                      ]
                    ),
                  ),
                )
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(15.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(laporan.judul ?? 'Tanpa Judul', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: titleColor), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert, color: Colors.grey),
                        color: isDark ? const Color(0xFF2C2C2C) : Colors.white,
                        onSelected: (value) {
                          if (value == 'edit') {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => EditLaporanScreen(laporan: laporan)));
                          } else if (value == 'delete' && laporan.id != null) {
                            _konfirmasiHapus(context, laporan.id!);
                          }
                        },
                        itemBuilder: (BuildContext context) => [
                          PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit, size: 18, color: isDark ? Colors.blue.shade300 : Colors.blue), const SizedBox(width: 10), Text('Edit', style: TextStyle(color: titleColor))])),
                          const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, size: 18, color: Colors.red), SizedBox(width: 10), Text('Hapus', style: TextStyle(color: Colors.red))])),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(children: [const Icon(Icons.location_on_outlined, size: 16, color: Colors.grey), const SizedBox(width: 5), Expanded(child: Text(laporan.alamatLokasi ?? '-', style: const TextStyle(color: Colors.grey, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis))]),
                  const SizedBox(height: 5),
                  Row(children: [const Icon(Icons.access_time, size: 16, color: Colors.grey), const SizedBox(width: 5), Text(date, style: const TextStyle(color: Colors.grey, fontSize: 12))]),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}