import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../pengguna/models/laporan_model.dart';
import '../../pengguna/services/laporan_service.dart';
import 'admin_detail_laporan_screen.dart'; // IMPORT DETAIL ADMIN

class DataLaporanScreen extends StatefulWidget {
  const DataLaporanScreen({super.key});

  @override
  State<DataLaporanScreen> createState() => _DataLaporanScreenState();
}

class _DataLaporanScreenState extends State<DataLaporanScreen> {
  final LaporanService _laporanService = LaporanService();
  
  String _searchQuery = '';
  String _filterStatus = 'Semua';
  final List<String> _statusList = ['Semua', 'Menunggu', 'Diproses', 'Selesai'];

  String _formatDate(DateTime? date) {
    if (date == null) return '-';
    const bulanFull = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
    
    String day = date.day.toString().padLeft(2, '0');
    String month = bulanFull[date.month - 1];
    String year = date.year.toString();
    String hour = date.hour.toString().padLeft(2, '0');
    String minute = date.minute.toString().padLeft(2, '0');
    
    return "$day $month $year, $hour.$minute";
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = MediaQuery.of(context).size.width >= 850;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Data Laporan', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text('Kelola dan tindak lanjuti semua laporan parkir liar.', style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
          const SizedBox(height: 30),
          
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))]
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: isDesktop
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(flex: 2, child: _buildSearchBar()),
                            const SizedBox(width: 20),
                            Expanded(flex: 1, child: Align(alignment: Alignment.centerRight, child: _buildFilterDropdown())),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildSearchBar(),
                            const SizedBox(height: 15),
                            Align(alignment: Alignment.centerLeft, child: _buildFilterDropdown()),
                          ],
                        ),
                ),
                
                Divider(height: 1, color: Colors.grey.shade200),

                StreamBuilder<QuerySnapshot>(
                  stream: _laporanService.getAllLaporanStream(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) return const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()));
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Padding(padding: EdgeInsets.all(40), child: Center(child: Text('Belum ada data laporan.')));

                    final filteredDocs = snapshot.data!.docs.where((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      final statusMatch = _filterStatus == 'Semua' || data['status'] == _filterStatus;
                      final searchMatch = (data['judul'] ?? '').toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
                                          (data['alamatLokasi'] ?? '').toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
                                          (data['namaPelapor'] ?? '').toString().toLowerCase().contains(_searchQuery.toLowerCase());
                      return statusMatch && searchMatch;
                    }).toList();

                    if (filteredDocs.isEmpty) return const Padding(padding: EdgeInsets.all(40), child: Center(child: Text('Laporan tidak ditemukan.')));

                    List<LaporanModel> laporans = filteredDocs.map((doc) => LaporanModel.fromFirestore(doc)).toList();

                    return isDesktop 
                        ? _buildDesktopDataTable(context, laporans)
                        : _buildMobileCardList(context, laporans);
                  }
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(10)),
      child: TextField(
        onChanged: (value) => setState(() => _searchQuery = value),
        decoration: InputDecoration(icon: Icon(Icons.search, color: Colors.grey.shade500), hintText: 'Cari laporan atau pelapor...', hintStyle: TextStyle(color: Colors.grey.shade500), border: InputBorder.none),
      ),
    );
  }

  Widget _buildFilterDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(10)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.filter_alt_outlined, color: Colors.grey.shade600, size: 20),
          const SizedBox(width: 10),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _filterStatus, icon: const Icon(Icons.keyboard_arrow_down, size: 20),
              style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600, fontSize: 14),
              items: _statusList.map((String status) => DropdownMenuItem<String>(value: status, child: Text(status))).toList(),
              onChanged: (String? newValue) { if (newValue != null) setState(() => _filterStatus = newValue); },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopDataTable(BuildContext context, List<LaporanModel> laporans) {
    return SizedBox(
      width: double.infinity,
      child: DataTable(
        horizontalMargin: 20, columnSpacing: 20, dataRowMaxHeight: 80, dataRowMinHeight: 70,
        headingTextStyle: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 0.5),
        columns: const [
          DataColumn(label: Text('ID / TANGGAL')), DataColumn(label: Text('PELAPOR')),
          DataColumn(label: Text('JUDUL & LOKASI')), DataColumn(label: Text('STATUS')),
          DataColumn(label: Text('AKSI')),
        ],
        rows: laporans.map((laporan) {
          String displayId = '#R${laporan.id?.substring(0, 4).toUpperCase() ?? '0000'}';
          String date = _formatDate(laporan.createdAt);
          
          Color statusBg = Colors.grey.shade100; Color statusText = Colors.grey;
          if (laporan.status == 'Diproses') { statusBg = const Color(0xFFF3E8FF); statusText = const Color(0xFF7E22CE); }
          else if (laporan.status == 'Selesai') { statusBg = const Color(0xFFDCFCE7); statusText = const Color(0xFF16A34A); }
          else if (laporan.status == 'Menunggu') { statusBg = const Color(0xFFFEF3C7); statusText = const Color(0xFFD97706); }

          return DataRow(
            cells: [
              DataCell(Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [Text(displayId, style: TextStyle(color: Colors.grey.shade500, fontSize: 12, fontWeight: FontWeight.w600)), const SizedBox(height: 4), Text(date, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87))])),
              // DATA DINAMIS NAMA PELAPOR DARI MODEL
              DataCell(Text(laporan.namaPelapor ?? 'Anonim', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87))),
              DataCell(Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [Text(laporan.judul ?? '-', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87), maxLines: 1, overflow: TextOverflow.ellipsis), const SizedBox(height: 4), Text(laporan.alamatLokasi ?? '-', style: TextStyle(color: Colors.grey.shade500, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis)])),
              DataCell(Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: statusBg, borderRadius: BorderRadius.circular(20), border: Border.all(color: statusText.withOpacity(0.3))), child: Text(laporan.status ?? '-', style: TextStyle(color: statusText, fontSize: 12, fontWeight: FontWeight.bold)))),
              DataCell(
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => AdminDetailLaporanScreen(laporan: laporan)));
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), elevation: 0, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                  child: const Row(mainAxisSize: MainAxisSize.min, children: [Text('Tindak Lanjuti', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)), SizedBox(width: 8), Icon(Icons.arrow_forward, color: Colors.white, size: 16)]),
                )
              ),
            ]
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMobileCardList(BuildContext context, List<LaporanModel> laporans) {
    return ListView.separated(
      shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), padding: const EdgeInsets.all(20), itemCount: laporans.length,
      separatorBuilder: (context, index) => const SizedBox(height: 15),
      itemBuilder: (context, index) {
        final laporan = laporans[index];
        String displayId = '#R${laporan.id?.substring(0, 4).toUpperCase() ?? '0000'}';
        String date = _formatDate(laporan.createdAt);
        
        Color statusBg = Colors.grey.shade100; Color statusText = Colors.grey;
        if (laporan.status == 'Diproses') { statusBg = const Color(0xFFF3E8FF); statusText = const Color(0xFF7E22CE); }
        else if (laporan.status == 'Selesai') { statusBg = const Color(0xFFDCFCE7); statusText = const Color(0xFF16A34A); }
        else if (laporan.status == 'Menunggu') { statusBg = const Color(0xFFFEF3C7); statusText = const Color(0xFFD97706); }

        return Container(
          padding: const EdgeInsets.all(16), decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(12)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('$displayId • $date', style: TextStyle(color: Colors.grey.shade600, fontSize: 12, fontWeight: FontWeight.bold)),
                  Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: statusBg, borderRadius: BorderRadius.circular(20), border: Border.all(color: statusText.withOpacity(0.3))), child: Text(laporan.status ?? '-', style: TextStyle(color: statusText, fontSize: 10, fontWeight: FontWeight.bold)))
                ],
              ),
              const SizedBox(height: 15),
              Text(laporan.judul ?? '-', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87)),
              const SizedBox(height: 8),
              Row(children: [const Icon(Icons.location_on_outlined, size: 14, color: Colors.grey), const SizedBox(width: 5), Expanded(child: Text(laporan.alamatLokasi ?? '-', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)))]),
              const SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // DATA DINAMIS NAMA PELAPOR DARI MODEL
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Pelapor', style: TextStyle(color: Colors.grey.shade500, fontSize: 11)), Text(laporan.namaPelapor ?? 'Anonim', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13))]),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => AdminDetailLaporanScreen(laporan: laporan)));
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                    child: const Text('Tindak Lanjuti', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ],
              )
            ],
          ),
        );
      },
    );
  }
}