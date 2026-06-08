import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart'; // IMPORT URL LAUNCHER
import 'package:laporparkir/admin/screens/admin_chat_screen.dart'; // Sesuaikan path Anda
import '../../pengguna/models/laporan_model.dart';
import '../../pengguna/services/laporan_service.dart';


class AdminDetailLaporanScreen extends StatefulWidget {
  final LaporanModel laporan;

  const AdminDetailLaporanScreen({super.key, required this.laporan});

  @override
  State<AdminDetailLaporanScreen> createState() => _AdminDetailLaporanScreenState();
}

class _AdminDetailLaporanScreenState extends State<AdminDetailLaporanScreen> {
  final LaporanService _laporanService = LaporanService();
  
  late String _selectedStatus;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Inisialisasi status awal dari data laporan
    _selectedStatus = widget.laporan.status ?? 'Menunggu';
  }

  // Helper untuk format tanggal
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

  // Fungsi simpan perubahan status ke Firestore
  Future<void> _simpanStatus() async {
    setState(() => _isLoading = true);
    try {
      await _laporanService.updateLaporan(widget.laporan.id!, {'status': _selectedStatus});
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Status berhasil diperbarui!', style: TextStyle(color: Colors.white)), backgroundColor: Colors.green, behavior: SnackBarBehavior.floating),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memperbarui: $e'), backgroundColor: Colors.redAccent, behavior: SnackBarBehavior.floating),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // --- FUNGSI BUKA GOOGLE MAPS YANG BENAR ---
  Future<void> _bukaGoogleMaps(String? lat, String? lng) async {
    if (lat == null || lng == null || lat == '-' || lng == '-') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Koordinat lokasi tidak valid/kosong.')),
      );
      return;
    }

    // Menggabungkan variabel lat dan lng ke dalam URL Google Maps
    final String googleMapsUrl = 'https://www.google.com/maps/search/?api=1&query=$lat,$lng';
    final Uri url = Uri.parse(googleMapsUrl);
    
    try {
      // LaunchMode.externalApplication memastikan HP akan mencoba membuka aplikasi Google Maps langsung (jika ada)
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Tidak dapat membuka Google Maps.')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error membuka maps: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = MediaQuery.of(context).size.width >= 850;
    String displayId = widget.laporan.id != null ? 'R${widget.laporan.id!.substring(0, 4).toUpperCase()}' : '-';

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: isDesktop 
        ? null 
        : AppBar(
            backgroundColor: const Color(0xFFF8F9FA),
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black87),
              onPressed: () => Navigator.pop(context),
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Detail Laporan', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 18)),
                Text('ID: $displayId', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
              ],
            ),
          ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isDesktop ? 30 : 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header khusus Desktop
              if (isDesktop)
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.black87),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Detail Laporan', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                          Text('ID: $displayId', style: TextStyle(color: Colors.grey.shade500, fontSize: 14)),
                        ],
                      ),
                    ],
                  ),
                ),

              // Layout Responsif
              LayoutBuilder(
                builder: (context, constraints) {
                  if (isDesktop) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 7, child: _buildMainContent()),
                        const SizedBox(width: 30),
                        Expanded(flex: 3, child: _buildSidePanel()), // Panggil Side Panel yang berisi 2 Card
                      ],
                    );
                  } else {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildMainContent(),
                        const SizedBox(height: 20),
                        _buildSidePanel(), // Panggil Side Panel yang berisi 2 Card
                      ],
                    );
                  }
                },
              )
            ],
          ),
        ),
      ),
    );
  }

  // --- KONTEN UTAMA (KIRI/ATAS) ---
  Widget _buildMainContent() {
    ImageProvider imageProvider;
    if (widget.laporan.fotoBuktiUrl != null && widget.laporan.fotoBuktiUrl!.isNotEmpty) {
      imageProvider = MemoryImage(base64Decode(widget.laporan.fotoBuktiUrl!));
    } else {
      imageProvider = const AssetImage('assets/images/parkirliar1.jpg');
    }

    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.grey.shade200)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
            child: Stack(
              children: [
                Image(image: imageProvider, height: 300, width: double.infinity, fit: BoxFit.cover),
                Container(
                  height: 300,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter, end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
                    )
                  ),
                ),
                Positioned(
                  bottom: 20, left: 20, right: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.laporan.judul ?? 'Tanpa Judul', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, color: Colors.redAccent, size: 16),
                          const SizedBox(width: 5),
                          Expanded(child: Text(widget.laporan.alamatLokasi ?? '-', style: const TextStyle(color: Colors.white70, fontSize: 13))),
                        ],
                      )
                    ],
                  ),
                )
              ],
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('DESKRIPSI PELANGGARAN', style: TextStyle(color: Colors.grey.shade500, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
                const SizedBox(height: 15),
                Text(widget.laporan.deskripsi ?? '-', style: const TextStyle(fontSize: 15, color: Colors.black87, height: 1.6)),
                const SizedBox(height: 30),
                
                LayoutBuilder(
                  builder: (context, constraints) {
                    return constraints.maxWidth > 400
                      ? Row(
                          children: [
                            Expanded(child: _buildDataBox('Kategori', widget.laporan.kategori ?? '-', Icons.local_offer_outlined, Colors.blue)),
                            const SizedBox(width: 15),
                            Expanded(child: _buildDataBox('Waktu Dilaporkan', _formatDate(widget.laporan.createdAt), Icons.calendar_today_outlined, Colors.orange)),
                          ],
                        )
                      : Column(
                          children: [
                            _buildDataBox('Kategori', widget.laporan.kategori ?? '-', Icons.local_offer_outlined, Colors.blue),
                            const SizedBox(height: 15),
                            _buildDataBox('Waktu Dilaporkan', _formatDate(widget.laporan.createdAt), Icons.calendar_today_outlined, Colors.orange),
                          ],
                        );
                  }
                ),
                const SizedBox(height: 15),
                // MENAMBAHKAN ONTAP UNTUK MEMBUKA GOOGLE MAPS
                _buildDataBox(
                  'Koordinat Lokasi', 
                  '${widget.laporan.latitude ?? '-'}, ${widget.laporan.longitude ?? '-'}', 
                  Icons.location_on_outlined, 
                  Colors.red,
                  onTap: () => _bukaGoogleMaps(widget.laporan.latitude, widget.laporan.longitude)
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  // --- MENAMBAHKAN PARAMETER onTap ---
  Widget _buildDataBox(String title, String value, IconData icon, MaterialColor color, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap, // Aksi klik ditambahkan di sini, tapi tidak mengubah UI/Font
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade100)),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: color.shade50, borderRadius: BorderRadius.circular(8)),
              child: Icon(icon, color: color.shade400, size: 20),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
                  const SizedBox(height: 4),
                  Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87)),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  // --- PANEL KANAN/BAWAH YANG BERISI 2 CARD: STATUS & PELAPOR ---
  Widget _buildSidePanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        
        // ==========================================
        // CARD 1: UPDATE STATUS
        // ==========================================
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.grey.shade200)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Update Status', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              
              _buildStatusOption('Menunggu', 'Menunggu Verifikasi', Icons.access_time),
              _buildStatusOption('Diproses', 'Diproses', Icons.warning_amber_rounded),
              _buildStatusOption('Selesai', 'Selesai (Ditindaklanjuti)', Icons.check_circle_outline),
              _buildStatusOption('Ditolak', 'Ditolak', Icons.cancel_outlined),
              
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _simpanStatus,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB), 
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    elevation: 0,
                  ),
                  child: _isLoading 
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Simpan Perubahan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              )
            ],
          ),
        ),
        
        const SizedBox(height: 20),

        // ==========================================
        // CARD 2: INFORMASI PELAPOR (NAMA DINAMIS)
        // ==========================================
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.grey.shade200)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Informasi Pelapor', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              Row(
                children: [
                  CircleAvatar(radius: 20, backgroundColor: Colors.grey.shade100, child: Icon(Icons.person_outline, color: Colors.grey.shade600)),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // NAMA DIAMBIL DARI MODEL
                        Text(widget.laporan.namaPelapor ?? 'Anonim', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                        // ID DIAMBIL DARI MODEL
                        Text('ID: ${widget.laporan.pelaporId ?? '-'}', style: TextStyle(color: Colors.grey.shade500, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  )
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => ChatScreen(
                        laporanId: widget.laporan.id!, // WAJIB DITAMBAHKAN
                        namaLawanBicara: widget.laporan.namaPelapor ?? 'Anonim',
                        roleAnda: 'Admin',
                      )));
                  },
                  icon: const Icon(Icons.chat_bubble_outline, size: 18, color: Colors.black87),
                  label: const Text('Kirim Pesan ke Pelapor', style: TextStyle(color: Colors.black87)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: BorderSide(color: Colors.grey.shade300),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              )
            ],
          ),
        )
      ],
    );
  }

  // Radio button buatan sendiri untuk Update Status
  Widget _buildStatusOption(String dbValue, String displayTitle, IconData icon) {
    bool isSelected = _selectedStatus == dbValue;
    return GestureDetector(
      onTap: () => setState(() => _selectedStatus = dbValue),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF3E8FF) : Colors.transparent, 
          border: Border.all(color: isSelected ? const Color(0xFFC084FC) : Colors.transparent),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: isSelected ? const Color(0xFF7E22CE) : Colors.grey.shade600),
            const SizedBox(width: 15),
            Expanded(
              child: Text(
                displayTitle, 
                style: TextStyle(
                  color: isSelected ? const Color(0xFF7E22CE) : Colors.black87, 
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 13
                )
              )
            ),
            if (isSelected)
              Container(
                width: 8, height: 8,
                decoration: const BoxDecoration(color: Color(0xFF7E22CE), shape: BoxShape.circle),
              )
          ],
        ),
      ),
    );
  }
}