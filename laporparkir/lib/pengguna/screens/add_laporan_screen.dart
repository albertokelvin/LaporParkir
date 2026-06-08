import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:convert'; 
import 'dart:typed_data'; 
import 'package:flutter/foundation.dart' show kIsWeb;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/laporan_model.dart';
import '../services/laporan_service.dart';

class AddLaporanScreen extends StatefulWidget {
  const AddLaporanScreen({super.key});

  @override
  State<AddLaporanScreen> createState() => _AddLaporanScreenState();
}

class _AddLaporanScreenState extends State<AddLaporanScreen> {
  final LaporanService _laporanService = LaporanService();

  final TextEditingController _alamatController = TextEditingController();
  final TextEditingController _judulController = TextEditingController();
  final TextEditingController _deskripsiController = TextEditingController();
  String? _kategoriTerpilih;
  
  String? _latitude;
  String? _longitude;

  XFile? _fotoBukti;
  final ImagePicker _picker = ImagePicker();

  final List<String> _kategoriList = [
    'Parkir di Trotoar', 
    'Parkir di Bahu Jalan', 
    'Menutupi Akses Gerbang', 
    'Parkir Ganda', 
    'Lainnya'
  ];

  void _tampilkanNotifikasiAtas(String pesan, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: isError ? Colors.redAccent : Colors.green,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(
          bottom: MediaQuery.of(context).size.height - 150, 
          left: 20, 
          right: 20,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Future<void> _dapatkanTitikGPS() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (!mounted) return;
      _tampilkanNotifikasiAtas('Layanan lokasi dinonaktifkan.', isError: true);
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (!mounted) return;
        _tampilkanNotifikasiAtas('Izin lokasi ditolak.', isError: true);
        return;
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      if (!mounted) return;
      _tampilkanNotifikasiAtas('Izin lokasi ditolak permanen.', isError: true);
      return;
    }

    showDialog(context: context, barrierDismissible: false, builder: (_) => const Center(child: CircularProgressIndicator()));
    
    try {
      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      if (!mounted) return;
      Navigator.pop(context); 
      
      setState(() {
        _latitude = position.latitude.toString();
        _longitude = position.longitude.toString();
      });
      _tampilkanNotifikasiAtas('Lokasi berhasil didapatkan!');
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);
      _tampilkanNotifikasiAtas('Gagal: $e', isError: true);
    }
  }

  Future<void> _ambilFoto(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(source: source, imageQuality: 20);
      if (pickedFile != null) {
        setState(() => _fotoBukti = pickedFile);
      }
    } catch (e) {
      _tampilkanNotifikasiAtas('Gagal mengambil gambar: $e', isError: true);
    }
  }

  Future<void> _kirimLaporan() async {
    if (_judulController.text.isEmpty || _kategoriTerpilih == null || _latitude == null || _alamatController.text.isEmpty || _fotoBukti == null) {
      _tampilkanNotifikasiAtas('Harap lengkapi semua data wajib (*)!', isError: true);
      return;
    }

    showDialog(context: context, barrierDismissible: false, builder: (_) => const Center(child: CircularProgressIndicator()));

    try {
      final User? currentUser = FirebaseAuth.instance.currentUser;
      String idPelapor = '-';
      String namaLengkapPelapor = 'Anonim';

      if (currentUser != null) {
        idPelapor = currentUser.uid;
        DocumentSnapshot userDoc = await FirebaseFirestore.instance.collection('users').doc(idPelapor).get();
        if (userDoc.exists) {
          final dataUser = userDoc.data() as Map<String, dynamic>;
          namaLengkapPelapor = dataUser['namaLengkap'] ?? 'Anonim';
        }
      }

      Uint8List imageBytes = await _fotoBukti!.readAsBytes();
      String base64Image = base64Encode(imageBytes);
      
      final laporan = LaporanModel(
        judul: _judulController.text,
        kategori: _kategoriTerpilih,
        deskripsi: _deskripsiController.text,
        alamatLokasi: _alamatController.text,
        latitude: _latitude,
        longitude: _longitude,
        fotoBuktiUrl: base64Image, 
        status: 'Menunggu', 
        isFavorite: false,
        pelaporId: idPelapor,               
        namaPelapor: namaLengkapPelapor,    
      );

      await _laporanService.addLaporan(laporan);
      
      if (!mounted) return;
      Navigator.pop(context); 
      Navigator.pop(context); 
      
      _tampilkanNotifikasiAtas('Laporan berhasil dikirim!');
    } catch (e) {
      Navigator.pop(context);
      _tampilkanNotifikasiAtas('Error: $e', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;

    return Scaffold(
      // Warna background otomatis ikut tema
      appBar: AppBar(
        title: Text('Lapor Parkir Liar', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 18)),
        elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back_ios, color: textColor, size: 20), onPressed: () => Navigator.pop(context)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel('Foto Bukti', isRequired: true),
            const SizedBox(height: 10),
            if (_fotoBukti != null)
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: kIsWeb 
                        ? Image.network(_fotoBukti!.path, width: double.infinity, height: 200, fit: BoxFit.cover)
                        : Image.file(File(_fotoBukti!.path), width: double.infinity, height: 200, fit: BoxFit.cover),
                  ),
                  Positioned(
                    top: 10, right: 10,
                    child: InkWell(
                      onTap: () => setState(() => _fotoBukti = null),
                      child: Container(padding: const EdgeInsets.all(8), decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: const Icon(Icons.delete_outline, color: Colors.red)),
                    ),
                  )
                ],
              )
            else
              Row(
                children: [
                  Expanded(child: _buildUploadButton(icon: Icons.camera_alt_outlined, label: 'Buka Kamera', color: Colors.blueAccent, borderColor: Colors.blueAccent.shade100, bgColor: isDark ? Colors.blue.withOpacity(0.1) : Colors.blue.shade50, onTap: () => _ambilFoto(ImageSource.camera))),
                  const SizedBox(width: 15),
                  Expanded(child: _buildUploadButton(icon: Icons.image_outlined, label: 'Pilih Galeri', color: isDark ? Colors.grey.shade300 : Colors.grey.shade700, borderColor: isDark ? Colors.grey.shade700 : Colors.grey.shade300, bgColor: isDark ? Colors.grey.shade800 : Colors.white, onTap: () => _ambilFoto(ImageSource.gallery))),
                ],
              ),
            const SizedBox(height: 25),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildLabel('Lokasi Kejadian', isRequired: true),
                TextButton.icon(
                  onPressed: _dapatkanTitikGPS,
                  icon: const Icon(Icons.near_me_outlined, size: 16, color: Colors.blueAccent),
                  label: const Text('Perbarui GPS', style: TextStyle(fontSize: 12, color: Colors.blueAccent, fontWeight: FontWeight.bold)),
                  style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                )
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(color: isDark ? Colors.grey.shade800 : Colors.white, border: Border.all(color: isDark ? Colors.grey.shade700 : Colors.grey.shade300), borderRadius: BorderRadius.circular(15)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _alamatController, maxLines: 2, minLines: 1, style: TextStyle(fontSize: 14, color: textColor),
                    decoration: InputDecoration(hintText: 'Masukkan detail alamat kejadian...', hintStyle: TextStyle(color: isDark ? Colors.grey.shade500 : Colors.grey.shade400, fontSize: 14), border: InputBorder.none, isDense: true, contentPadding: EdgeInsets.zero),
                  ),
                  Divider(height: 20, color: isDark ? Colors.grey.shade700 : Colors.grey.shade300),
                  Text(_latitude != null && _longitude != null ? 'Lat: $_latitude, Lng: $_longitude' : 'Lat: -, Lng: -', style: TextStyle(color: isDark ? Colors.grey.shade400 : Colors.grey.shade500, fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const SizedBox(height: 25),

            _buildLabel('Judul Laporan', isRequired: true),
            const SizedBox(height: 10),
            _buildTextField(controller: _judulController, hint: 'Contoh: Mobil parkir di atas trotoar'),
            const SizedBox(height: 25),

            _buildLabel('Kategori Pelanggaran', isRequired: true),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: _kategoriTerpilih,
              dropdownColor: isDark ? Colors.grey.shade800 : Colors.white,
              hint: Text('Pilih Kategori', style: TextStyle(color: isDark ? Colors.grey.shade500 : Colors.grey.shade400, fontSize: 14)),
              icon: const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
              decoration: InputDecoration(
                filled: true,
                fillColor: isDark ? Colors.grey.shade800 : Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: isDark ? Colors.grey.shade700 : Colors.grey.shade300)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: isDark ? Colors.grey.shade700 : Colors.grey.shade300)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Colors.blueAccent)),
              ),
              items: _kategoriList.map((String kategori) {
                return DropdownMenuItem<String>(value: kategori, child: Text(kategori, style: TextStyle(fontSize: 14, color: textColor)));
              }).toList(),
              onChanged: (String? newValue) => setState(() => _kategoriTerpilih = newValue),
            ),
            const SizedBox(height: 25),

            _buildLabel('Deskripsi Kejadian', isRequired: true),
            const SizedBox(height: 10),
            _buildTextField(controller: _deskripsiController, hint: 'Ceritakan detail kejadian secara singkat...', maxLines: 4),
            const SizedBox(height: 30),

            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(color: isDark ? Colors.blue.withOpacity(0.1) : Colors.blue.shade50, borderRadius: BorderRadius.circular(12)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline, color: Colors.blueAccent, size: 20),
                  const SizedBox(width: 10),
                  Expanded(child: Text('Pastikan foto jelas. Laporan palsu dapat mengakibatkan pemblokiran akun.', style: TextStyle(color: isDark ? Colors.blue.shade200 : Colors.blue.shade800, fontSize: 12, height: 1.5))),
                ],
              ),
            ),
            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _kirimLaporan,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), elevation: 0),
                child: const Text('Kirim Laporan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text, {bool isRequired = false}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return RichText(text: TextSpan(text: text, style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 14, fontWeight: FontWeight.bold), children: isRequired ? const [TextSpan(text: ' *', style: TextStyle(color: Colors.red))] : []));
  }

  Widget _buildUploadButton({required IconData icon, required String label, required Color color, required Color borderColor, required Color bgColor, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap, borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 25),
        decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(15), border: Border.all(color: borderColor, style: BorderStyle.solid)),
        child: Column(children: [Icon(icon, color: color, size: 30), const SizedBox(height: 10), Text(label, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w500))]),
      ),
    );
  }

  Widget _buildTextField({required TextEditingController controller, required String hint, int maxLines = 1}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextField(
      controller: controller, maxLines: maxLines, 
      style: TextStyle(fontSize: 14, color: isDark ? Colors.white : Colors.black87),
      decoration: InputDecoration(
        filled: true,
        fillColor: isDark ? Colors.grey.shade800 : Colors.white,
        hintText: hint, 
        hintStyle: TextStyle(color: isDark ? Colors.grey.shade500 : Colors.grey.shade400, fontSize: 14), 
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: isDark ? Colors.grey.shade700 : Colors.grey.shade300)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: isDark ? Colors.grey.shade700 : Colors.grey.shade300)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Colors.blueAccent)),
      ),
    );
  }
}