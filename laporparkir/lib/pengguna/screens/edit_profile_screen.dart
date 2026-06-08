import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import 'dart:convert';
import '../../auth/services/auth_service.dart';
import 'package:laporparkir/auth/models/pengguna_model.dart';

class EditProfileScreen extends StatefulWidget {
  final PenggunaModel pengguna;
  
  const EditProfileScreen({super.key, required this.pengguna});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final AuthService _authService = AuthService();
  
  late TextEditingController _namaController;
  late TextEditingController _phoneController;
  String? _fotoUrl;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(text: widget.pengguna.namaLengkap);
    _phoneController = TextEditingController(text: widget.pengguna.nomorTelepon);
    _fotoUrl = widget.pengguna.fotoUrl;
  }

  Future<void> _pilihDanUploadFoto() async {
    final XFile? pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 20);
    
    if (pickedFile != null) {
      setState(() => _isLoading = true);
      try {
        Uint8List imageBytes = await pickedFile.readAsBytes();
        await _authService.updateProfilePictureBase64(imageBytes);
        String base64Baru = base64Encode(imageBytes);
        
        setState(() {
          _fotoUrl = base64Baru;
        });

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Foto profil berhasil diubah!')));
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal: $e')));
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _simpanPerubahan() async {
    if (_namaController.text.isEmpty || _phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Data tidak boleh kosong!')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _authService.updateProfile(_namaController.text.trim(), _phoneController.text.trim());

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profil berhasil diperbarui!')));
      Navigator.pop(context); 
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;

    ImageProvider imageProvider;
    if (_fotoUrl != null && _fotoUrl!.isNotEmpty) {
      imageProvider = MemoryImage(base64Decode(_fotoUrl!));
    } else {
      String namaEncode = Uri.encodeComponent(_namaController.text.isNotEmpty ? _namaController.text : 'User');
      imageProvider = NetworkImage('https://ui-avatars.com/api/?name=$namaEncode&background=0D8ABC&color=fff&size=150');
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Edit Profil', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 18)),
        elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back_ios, color: textColor, size: 20), onPressed: () => Navigator.pop(context)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Center(
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 60, 
                    backgroundColor: Colors.grey.shade300, 
                    backgroundImage: imageProvider,
                  ),
                  InkWell(
                    onTap: _pilihDanUploadFoto,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: Colors.blueAccent, shape: BoxShape.circle, border: Border.all(color: isDark ? const Color(0xFF121212) : Colors.white, width: 3)),
                      child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),

            _buildLabel('Nama Lengkap'),
            const SizedBox(height: 8),
            _buildTextField(hintText: 'Nama lengkap Anda', icon: Icons.person_outline, controller: _namaController),
            const SizedBox(height: 20),

            _buildLabel('Nomor Telepon'),
            const SizedBox(height: 8),
            _buildTextField(hintText: 'Contoh: 08123456789', icon: Icons.phone_outlined, controller: _phoneController, keyboardType: TextInputType.phone),
            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _simpanPerubahan,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0),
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

  Widget _buildLabel(String text) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Align(alignment: Alignment.centerLeft, child: Text(text, style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 13, fontWeight: FontWeight.w600)));
  }

  Widget _buildTextField({required String hintText, required IconData icon, required TextEditingController controller, TextInputType keyboardType = TextInputType.text}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: TextStyle(color: isDark ? Colors.white : Colors.black87),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: isDark ? Colors.grey.shade500 : Colors.grey.shade400, fontSize: 14),
        prefixIcon: Icon(icon, color: isDark ? Colors.grey.shade400 : Colors.grey.shade500, size: 20),
        filled: true, 
        fillColor: isDark ? Colors.grey.shade800 : Colors.grey.shade50,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: isDark ? Colors.grey.shade700 : Colors.grey.shade300)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.blueAccent)),
      ),
    );
  }
}