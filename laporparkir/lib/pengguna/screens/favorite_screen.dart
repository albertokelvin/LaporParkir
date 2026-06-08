import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
// Pastikan path model dan detail screen sesuai dengan struktur folder Anda
import '../models/laporan_model.dart';
import 'detail_laporan_screen.dart';

class FavoritScreen extends StatelessWidget {
  const FavoritScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Deteksi Tema Global (Untuk Text saat kosong)
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      // backgroundColor dihapus agar otomatis mengikuti Theme di main.dart
      appBar: AppBar(
        // backgroundColor dihapus agar otomatis mengikuti Theme di main.dart
        elevation: 0,
        title: const Text(
          'Laporan Tersimpan',
          // Hapus color: Colors.black agar teks otomatis berubah putih saat gelap
          style: TextStyle(
            fontWeight: FontWeight.bold, 
            fontSize: 20
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        // Query Firestore: Hanya ambil laporan yang isFavorite-nya bernilai true
        stream: FirebaseFirestore.instance
            .collection('laporan')
            .where('isFavorite', isEqualTo: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Text(
                'Belum ada laporan yang disimpan.',
                style: TextStyle(color: isDark ? Colors.grey.shade400 : Colors.grey),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final laporan = LaporanModel.fromFirestore(snapshot.data!.docs[index]);
              
              // Format tanggal
              String formattedDate = '-';
              if (laporan.createdAt != null) {
                formattedDate = "${laporan.createdAt!.day}/${laporan.createdAt!.month}/${laporan.createdAt!.year}";
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 15),
                child: _buildSavedReportCard(
                  context: context,
                  laporan: laporan,
                  date: formattedDate,
                ),
              );
            },
          );
        },
      ),
    );
  }

  // --- WIDGET HELPER UNTUK KARTU HORIZONTAL ---
  Widget _buildSavedReportCard({
    required BuildContext context,
    required LaporanModel laporan,
    required String date,
  }) {
    // 1. DETEKSI TEMA UNTUK KARTU INI
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Warna teks dan card disesuaikan secara dinamis
    final Color textColor = isDark ? Colors.white : Colors.black87;
    final Color iconCircleBg = isDark ? Colors.grey.shade800 : Colors.white;

    // Menentukan warna badge status
    Color statusBgColor = isDark ? Colors.grey.shade800 : Colors.grey.shade200;
    Color statusTextColor = isDark ? Colors.grey.shade300 : Colors.grey.shade800;
    
    if (laporan.status == 'Diproses') {
      statusBgColor = isDark ? Colors.orange.withOpacity(0.2) : Colors.orange.shade100;
      statusTextColor = isDark ? Colors.orange.shade300 : Colors.orange.shade800;
    } else if (laporan.status == 'Selesai') {
      statusBgColor = isDark ? Colors.green.withOpacity(0.2) : Colors.green.shade100;
      statusTextColor = isDark ? Colors.green.shade300 : Colors.green.shade800;
    }

    return Card(
      elevation: 2,
      // Hapus penetapan warna kaku, biarkan Card mengambil warna dari Theme.cardColor di main.dart
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      clipBehavior: Clip.antiAlias, // Penting agar gambar mengikuti lengkungan Card
      child: InkWell(
        onTap: () {
          // Navigasi ke Halaman Detail dengan membawa data model
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => DetailLaporanScreen(laporan: laporan)),
          );
        },
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start, // Agar konten sejajar di atas
          children: [
            // 1. Bagian Gambar & Icon Heart (Kiri)
            Stack(
              children: [
                Image.asset(
                  'assets/images/parkirliar1.jpg', // Gambar dummy
                  height: 120, // Tinggi tetap untuk kartu horizontal
                  width: 110,  // Lebar tetap untuk porsi gambar
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 120,
                    width: 110,
                    color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
                    child: const Icon(Icons.image_not_supported, color: Colors.grey),
                  ),
                ),
                // Icon Heart (Favorit) di atas gambar
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: iconCircleBg, // DINAMIS: Gelap saat dark mode, Putih saat light mode
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.favorite, color: Colors.redAccent, size: 16),
                  ),
                )
              ],
            ),
            
            // 2. Bagian Informasi (Kanan)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Judul
                    Text(
                      laporan.judul ?? 'Tanpa Judul',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textColor), // WARNA DINAMIS
                      maxLines: 2, // Maksimal 2 baris agar rapi
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    
                    // Badge Status
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusBgColor, // WARNA DINAMIS
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        laporan.status ?? 'Menunggu',
                        style: TextStyle(
                          color: statusTextColor, // WARNA DINAMIS
                          fontSize: 10, 
                          fontWeight: FontWeight.bold
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    
                    // Lokasi
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            laporan.alamatLokasi ?? '-',
                            style: const TextStyle(color: Colors.grey, fontSize: 11),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    
                    // Tanggal
                    Row(
                      children: [
                        const Icon(Icons.access_time, size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          date,
                          style: const TextStyle(color: Colors.grey, fontSize: 11),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}