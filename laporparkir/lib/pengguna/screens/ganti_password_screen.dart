import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../auth/services/auth_service.dart';

class GantiPasswordScreen extends StatefulWidget {
  const GantiPasswordScreen({super.key});

  @override
  State<GantiPasswordScreen> createState() => _GantiPasswordScreenState();
}

class _GantiPasswordScreenState extends State<GantiPasswordScreen> {
  final AuthService _authService = AuthService();
  
  bool _obscureLama = true;
  bool _obscureBaru = true;
  bool _obscureKonfirmasi = true;
  bool _isLoading = false;

  final TextEditingController _lamaController = TextEditingController();
  final TextEditingController _baruController = TextEditingController();
  final TextEditingController _konfirmasiController = TextEditingController();

  Future<void> _simpanPassword() async {
    if (_lamaController.text.isEmpty || _baruController.text.isEmpty || _konfirmasiController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Semua kolom harus diisi.')));
      return;
    }

    if (_baruController.text != _konfirmasiController.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Konfirmasi password tidak cocok.')));
      return;
    }

    if (_baruController.text.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password baru minimal 8 karakter.')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _authService.changePassword(_lamaController.text.trim(), _baruController.text.trim());
      
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password berhasil diubah!')));
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      String pesan = 'Terjadi kesalahan.';
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        pesan = 'Password lama Anda salah.';
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back, color: textColor), onPressed: () => Navigator.pop(context)),
        title: Text('Ganti Password', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 20)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pastikan password baru Anda terdiri dari minimal 8 karakter.', style: TextStyle(color: isDark ? Colors.grey.shade400 : Colors.grey, fontSize: 14)),
            const SizedBox(height: 30),
            _buildPasswordField('Password Lama', _obscureLama, _lamaController, () => setState(() => _obscureLama = !_obscureLama), isDark),
            const SizedBox(height: 20),
            _buildPasswordField('Password Baru', _obscureBaru, _baruController, () => setState(() => _obscureBaru = !_obscureBaru), isDark),
            const SizedBox(height: 20),
            _buildPasswordField('Konfirmasi Password Baru', _obscureKonfirmasi, _konfirmasiController, () => setState(() => _obscureKonfirmasi = !_obscureKonfirmasi), isDark),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _simpanPassword,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), elevation: 0),
                child: _isLoading 
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Simpan Password', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPasswordField(String label, bool isObscure, TextEditingController controller, VoidCallback toggleVisibility, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: isDark ? Colors.white : Colors.black87)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: isObscure,
          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
          decoration: InputDecoration(
            hintText: 'Masukkan $label',
            hintStyle: TextStyle(color: isDark ? Colors.grey.shade500 : Colors.grey.shade400, fontSize: 14),
            filled: true, 
            fillColor: isDark ? Colors.grey.shade800 : Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: isDark ? Colors.grey.shade700 : Colors.grey.shade200)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: isDark ? Colors.grey.shade700 : Colors.grey.shade200)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Colors.blueAccent)),
            suffixIcon: IconButton(icon: Icon(isObscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: isDark ? Colors.grey.shade400 : Colors.grey), onPressed: toggleVisibility),
          ),
        ),
      ],
    );
  }
}