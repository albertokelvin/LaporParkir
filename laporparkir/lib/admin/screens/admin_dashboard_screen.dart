import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../pengguna/models/laporan_model.dart';
import '../../pengguna/services/laporan_service.dart';
import 'admin_detail_laporan_screen.dart'; // IMPORT DETAIL ADMIN

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  String _getBulanIndo(int bulan) {
    const daftarBulan = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
    return daftarBulan[bulan - 1];
  }

  @override
  Widget build(BuildContext context) {
    final LaporanService laporanService = LaporanService();
    final bool isDesktop = MediaQuery.of(context).size.width >= 850;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Dashboard', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text('Ringkasan aktivitas pelaporan parkir liar (Hari Ini).', style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
          const SizedBox(height: 30),

          // --- KARTU STATISTIK ---
          StreamBuilder<QuerySnapshot>(
            stream: laporanService.getAllLaporanStream(),
            builder: (context, snapshot) {
              int total = 0, menunggu = 0, diproses = 0, selesai = 0;
              
              if (snapshot.hasData) {
                DateTime now = DateTime.now();
                for (var doc in snapshot.data!.docs) {
                  final data = doc.data() as Map<String, dynamic>;
                  if (data['createdAt'] != null) {
                    DateTime createdAt = (data['createdAt'] as Timestamp).toDate();
                    bool isToday = createdAt.year == now.year && createdAt.month == now.month && createdAt.day == now.day;
                    
                    if (isToday) {
                      total++;
                      if (data['status'] == 'Menunggu') menunggu++;
                      else if (data['status'] == 'Diproses') diproses++;
                      else if (data['status'] == 'Selesai') selesai++;
                    }
                  }
                }
              }

              return isDesktop
                  ? Row(
                      children: [
                        Expanded(child: _buildStatCard('TOTAL HARI INI', total.toString(), Icons.assignment_outlined, const Color(0xFF3B82F6))),
                        const SizedBox(width: 20),
                        Expanded(child: _buildStatCard('MENUNGGU VERIFIKASI', menunggu.toString(), Icons.access_time, const Color(0xFFF59E0B))),
                        const SizedBox(width: 20),
                        Expanded(child: _buildStatCard('SEDANG DIPROSES', diproses.toString(), Icons.warning_amber_rounded, const Color(0xFF8B5CF6))),
                        const SizedBox(width: 20),
                        Expanded(child: _buildStatCard('SELESAI', selesai.toString(), Icons.check_circle_outline, const Color(0xFF10B981))),
                      ],
                    )
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          SizedBox(width: 260, child: _buildStatCard('TOTAL HARI INI', total.toString(), Icons.assignment_outlined, const Color(0xFF3B82F6))),
                          const SizedBox(width: 15),
                          SizedBox(width: 260, child: _buildStatCard('MENUNGGU VERIFIKASI', menunggu.toString(), Icons.access_time, const Color(0xFFF59E0B))),
                          const SizedBox(width: 15),
                          SizedBox(width: 260, child: _buildStatCard('SEDANG DIPROSES', diproses.toString(), Icons.warning_amber_rounded, const Color(0xFF8B5CF6))),
                          const SizedBox(width: 15),
                          SizedBox(width: 260, child: _buildStatCard('SELESAI', selesai.toString(), Icons.check_circle_outline, const Color(0xFF10B981))),
                        ],
                      ),
                    );
            }
          ),
          const SizedBox(height: 40),

          // --- LAPORAN TERBARU ---
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.grey.shade200)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Laporan Terbaru Hari Ini', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    TextButton(onPressed: () {}, child: const Text('Lihat Semua →', style: TextStyle(color: Colors.blueAccent))),
                  ],
                ),
                const SizedBox(height: 20),
                
                StreamBuilder<QuerySnapshot>(
                  stream: laporanService.getAllLaporanStream(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Padding(padding: EdgeInsets.all(20), child: Text('Belum ada laporan hari ini')));

                    DateTime now = DateTime.now();
                    List<LaporanModel> laporanHariIni = snapshot.data!.docs
                        .map((doc) => LaporanModel.fromFirestore(doc))
                        .where((lap) {
                          if (lap.createdAt == null) return false;
                          return lap.createdAt!.year == now.year && lap.createdAt!.month == now.month && lap.createdAt!.day == now.day;
                        })
                        .take(5)
                        .toList();

                    if (laporanHariIni.isEmpty) return const Center(child: Padding(padding: EdgeInsets.all(20), child: Text('Belum ada laporan hari ini')));

                    return isDesktop 
                      ? _buildDesktopTable(context, laporanHariIni) 
                      : _buildMobileList(context, laporanHariIni);
                  }
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String count, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withOpacity(0.25)), 
        gradient: LinearGradient(
          begin: Alignment.centerLeft, end: Alignment.centerRight,
          colors: [Colors.white, color.withOpacity(0.5)],
        ),
        boxShadow: [BoxShadow(color: color.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))]
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title, style: TextStyle(color: Colors.grey.shade700, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                const SizedBox(height: 5),
                Text(count, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.black87)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopTable(BuildContext context, List<LaporanModel> laporans) {
    return SizedBox(
      width: double.infinity,
      child: DataTable(
        horizontalMargin: 0, columnSpacing: 20,
        headingTextStyle: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.bold, fontSize: 12),
        columns: const [
          DataColumn(label: Text('PELAPOR')), DataColumn(label: Text('KATEGORI')),
          DataColumn(label: Text('LOKASI')), DataColumn(label: Text('STATUS')),
          DataColumn(label: Text('TANGGAL')), DataColumn(label: Text('AKSI')),
        ],
        rows: laporans.map((laporan) {
          String date = laporan.createdAt != null ? "${laporan.createdAt!.day} ${_getBulanIndo(laporan.createdAt!.month)} ${laporan.createdAt!.year}" : '-';
          Color statusBg = Colors.grey.shade100; Color statusText = Colors.grey;
          if (laporan.status == 'Diproses') { statusBg = Colors.purple.shade50; statusText = Colors.purple; }
          else if (laporan.status == 'Selesai') { statusBg = Colors.green.shade50; statusText = Colors.green; }
          else if (laporan.status == 'Menunggu') { statusBg = Colors.orange.shade50; statusText = Colors.orange; }

          return DataRow(cells: [
            // MENAMPILKAN NAMA PELAPOR SECARA DINAMIS
            DataCell(Text(laporan.namaPelapor ?? 'Anonim', style: const TextStyle(fontWeight: FontWeight.w600))),
            DataCell(Text(laporan.kategori ?? '-')),
            DataCell(Text(laporan.alamatLokasi ?? '-', maxLines: 1, overflow: TextOverflow.ellipsis)),
            DataCell(Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: statusBg, borderRadius: BorderRadius.circular(20), border: Border.all(color: statusText.withOpacity(0.5))), child: Text(laporan.status ?? '-', style: TextStyle(color: statusText, fontSize: 12, fontWeight: FontWeight.bold)))),
            DataCell(Text(date)),
            DataCell(
              TextButton(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => AdminDetailLaporanScreen(laporan: laporan)));
                }, 
                child: const Text('Detail')
              )
            ),
          ]);
        }).toList(),
      ),
    );
  }

  Widget _buildMobileList(BuildContext context, List<LaporanModel> laporans) {
    return ListView.separated(
      shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: laporans.length,
      separatorBuilder: (context, index) => const SizedBox(height: 15),
      itemBuilder: (context, index) {
        final laporan = laporans[index];
        String date = laporan.createdAt != null ? "${laporan.createdAt!.day} ${_getBulanIndo(laporan.createdAt!.month)} ${laporan.createdAt!.year}" : '-';
        Color statusBg = Colors.grey.shade100; Color statusText = Colors.grey;
        if (laporan.status == 'Diproses') { statusBg = Colors.purple.shade50; statusText = Colors.purple; }
        else if (laporan.status == 'Selesai') { statusBg = Colors.green.shade50; statusText = Colors.green; }
        else if (laporan.status == 'Menunggu') { statusBg = Colors.orange.shade50; statusText = Colors.orange; }

        return Container(
          padding: const EdgeInsets.all(15), decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(12)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: Text(laporan.kategori ?? 'Kategori', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                  Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: statusBg, borderRadius: BorderRadius.circular(10)), child: Text(laporan.status ?? '-', style: TextStyle(color: statusText, fontSize: 10, fontWeight: FontWeight.bold)))
                ],
              ),
              const SizedBox(height: 10),
              Row(children: [const Icon(Icons.location_on, size: 14, color: Colors.grey), const SizedBox(width: 5), Expanded(child: Text(laporan.alamatLokasi ?? '-', style: TextStyle(color: Colors.grey.shade700, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis))]),
              const SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // MENAMPILKAN NAMA PELAPOR SECARA DINAMIS
                  Row(children: [const Icon(Icons.person, size: 14, color: Colors.grey), const SizedBox(width: 5), Text(laporan.namaPelapor ?? 'Anonim', style: TextStyle(color: Colors.grey.shade600, fontSize: 12))]),
                  Text(date, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                ],
              ),
              const Divider(),
              Align(
                alignment: Alignment.centerRight, 
                child: TextButton(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => AdminDetailLaporanScreen(laporan: laporan)));
                  }, 
                  child: const Text('Lihat Detail')
                )
              )
            ],
          ),
        );
      },
    );
  }
}