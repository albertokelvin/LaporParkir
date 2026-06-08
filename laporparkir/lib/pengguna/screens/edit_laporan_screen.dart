import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../models/laporan_model.dart';
import '../services/laporan_service.dart';

class EditLaporanScreen extends StatefulWidget {
  final LaporanModel laporan;
  
  const EditLaporanScreen({super.key, required this.laporan});

  @override
  State<EditLaporanScreen> createState() => _EditLaporanScreenState();
}

class _EditLaporanScreenState extends State<EditLaporanScreen> {
  final LaporanService _laporanService = LaporanService();
  
  late TextEditingController _judulController;
  late TextEditingController _deskripsiController;
  String? _kategoriTerpilih;
  
  // Variabel untuk menampung gambar
  String? _fotoBase64Lama;
  XFile? _fotoBaru;
  final ImagePicker _picker = ImagePicker();

  bool _isLoading = false;

  final List<String> _kategoriList = [
    'Parkir di Trotoar', 'Parkir di Bahu Jalan', 'Menutupi Akses Gerbang', 'Parkir Ganda', 'Lainnya'
  ];

  @override
  void initState() {
    super.initState();
    _judulController = TextEditingController(text: widget.laporan.judul);
    _deskripsiController = TextEditingController(text: widget.laporan.deskripsi);
    _fotoBase64Lama = widget.laporan.fotoBuktiUrl;
    
    if (_kategoriList.contains(widget.laporan.kategori)) {
      _kategoriTerpilih = widget.laporan.kategori;
    }
  }

  void _tampilkanNotifikasiAtas(String pesan, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: isError ? Colors.redAccent : Colors.green,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(bottom: MediaQuery.of(context).size.height - 150, left: 20, right: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Future<void> _ambilFotoBaru(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(source: source, imageQuality: 20);
      if (pickedFile != null) {
        setState(() {
          _fotoBaru = pickedFile;
          _fotoBase64Lama = null; // Hapus foto lama dari tampilan
        });
      }
    } catch (e) {
      _tampilkanNotifikasiAtas('Gagal mengambil gambar: $e', isError: true);
    }
  }

  Future<void> _simpanPerubahan() async {
    if (_judulController.text.isEmpty || _kategoriTerpilih == null) {
      _tampilkanNotifikasiAtas('Harap lengkapi Judul dan Kategori!', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      String? finalBase64Url = widget.laporan.fotoBuktiUrl; // Default pakai yang lama

      if (_fotoBaru != null) {
        Uint8List imageBytes = await _fotoBaru!.readAsBytes();
        finalBase64Url = base64Encode(imageBytes);
      }

      Map<String, dynamic> updateData = {
        'judul': _judulController.text.trim(),
        'deskripsi': _deskripsiController.text.trim(),
        'kategori': _kategoriTerpilih,
        'fotoBuktiUrl': finalBase64Url, 
      };

      await _laporanService.updateLaporan(widget.laporan.id!, updateData);
      
      if (!mounted) return;
      Navigator.pop(context); 
      _tampilkanNotifikasiAtas('Laporan berhasil diperbarui!');
    } catch (e) {
      _tampilkanNotifikasiAtas('Error: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    // Hapus warna background kaku agar ikut Theme Global

    return Scaffold(
      appBar: AppBar(
        title: Text('Edit Laporan', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 18)),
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
            if (_fotoBase64Lama != null && _fotoBase64Lama!.isNotEmpty)
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.memory(base64Decode(_fotoBase64Lama!), width: double.infinity, height: 200, fit: BoxFit.cover),
                  ),
                  Positioned(
                    top: 10, right: 10,
                    child: InkWell(
                      onTap: () => setState(() => _fotoBase64Lama = null), 
                      child: Container(padding: const EdgeInsets.all(8), decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: const Icon(Icons.delete_outline, color: Colors.red)),
                    ),
                  )
                ],
              )
            else if (_fotoBaru != null)
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: kIsWeb 
                        ? Image.network(_fotoBaru!.path, width: double.infinity, height: 200, fit: BoxFit.cover)
                        : Image.file(File(_fotoBaru!.path), width: double.infinity, height: 200, fit: BoxFit.cover),
                  ),
                  Positioned(
                    top: 10, right: 10,
                    child: InkWell(
                      onTap: () => setState(() => _fotoBaru = null),
                      child: Container(padding: const EdgeInsets.all(8), decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: const Icon(Icons.delete_outline, color: Colors.red)),
                    ),
                  )
                ],
              )
            else
              Row(
                children: [
                  Expanded(child: _buildUploadButton(icon: Icons.camera_alt_outlined, label: 'Buka Kamera', color: Colors.blueAccent, borderColor: Colors.blueAccent.shade100, bgColor: isDark ? Colors.blue.withOpacity(0.1) : Colors.blue.shade50, onTap: () => _ambilFotoBaru(ImageSource.camera))),
                  const SizedBox(width: 15),
                  Expanded(child: _buildUploadButton(icon: Icons.image_outlined, label: 'Pilih Galeri', color: isDark ? Colors.grey.shade300 : Colors.grey.shade700, borderColor: isDark ? Colors.grey.shade700 : Colors.grey.shade300, bgColor: isDark ? Colors.grey.shade800 : Colors.white, onTap: () => _ambilFotoBaru(ImageSource.gallery))),
                ],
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
              decoration: InputDecoration(
                filled: true,
                fillColor: isDark ? Colors.grey.shade800 : Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: isDark ? Colors.grey.shade700 : Colors.grey.shade300)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: isDark ? Colors.grey.shade700 : Colors.grey.shade300)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Colors.blueAccent)),
              ),
              items: _kategoriList.map((String kategori) => DropdownMenuItem<String>(value: kategori, child: Text(kategori, style: TextStyle(fontSize: 14, color: textColor)))).toList(),
              onChanged: (String? newValue) => setState(() => _kategoriTerpilih = newValue),
            ),
            const SizedBox(height: 25),

            _buildLabel('Deskripsi Kejadian'),
            const SizedBox(height: 10),
            _buildTextField(controller: _deskripsiController, hint: 'Ceritakan detail kejadian secara singkat...', maxLines: 4),
            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _simpanPerubahan,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), elevation: 0),
                child: _isLoading 
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Simpan Perubahan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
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