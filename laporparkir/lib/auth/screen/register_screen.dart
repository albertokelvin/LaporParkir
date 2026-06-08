import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart'; 
import '../services/auth_service.dart';
import '../models/pengguna_model.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final AuthService _authService = AuthService();
  
  bool _obscurePassword = true;
  bool _isLoading = false;

  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  Future<void> _daftarSekarang() async {
    if (_namaController.text.isEmpty || _emailController.text.isEmpty || 
        _phoneController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harap isi semua kolom pendaftaran!'))
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final penggunaBaru = PenggunaModel(
        namaLengkap: _namaController.text.trim(),
        email: _emailController.text.trim(),
        nomorTelepon: _phoneController.text.trim(),
      );

      await _authService.registerUser(penggunaBaru, _passwordController.text.trim());

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pendaftaran berhasil! Silakan masuk.'))
      );
      
      Navigator.pop(context);

    } on FirebaseAuthException catch (e) {
      String pesanError = 'Terjadi kesalahan.';
      if (e.code == 'weak-password') pesanError = 'Password terlalu lemah (minimal 8 karakter).';
      else if (e.code == 'email-already-in-use') pesanError = 'Email sudah terdaftar.';
      else if (e.code == 'invalid-email') pesanError = 'Format email tidak valid.';
      
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesanError)));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Deteksi Tema
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color textColor = isDark ? Colors.white : Colors.black87;
    final Color subtitleColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor, // Otomatis ikut tema global
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Icon(Icons.arrow_back_ios, color: textColor, size: 20),
              ),
              const SizedBox(height: 30),
              Text('Buat Akun Baru', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: textColor)),
              const SizedBox(height: 8),
              Text('Daftar untuk mulai melaporkan parkir liar', style: TextStyle(fontSize: 14, color: subtitleColor)),
              const SizedBox(height: 40),

              _buildLabel('Nama Lengkap', textColor),
              const SizedBox(height: 8),
              _buildTextField(hintText: 'Masukkan nama lengkap', icon: Icons.person_outline, obscureText: false, controller: _namaController, isDark: isDark),
              const SizedBox(height: 20),

              _buildLabel('Email', textColor),
              const SizedBox(height: 8),
              _buildTextField(hintText: 'Masukkan email aktif', icon: Icons.email_outlined, obscureText: false, controller: _emailController, keyboardType: TextInputType.emailAddress, isDark: isDark),
              const SizedBox(height: 20),

              _buildLabel('Nomor Telepon', textColor),
              const SizedBox(height: 8),
              _buildTextField(
                hintText: 'Contoh: 08123456789', 
                icon: Icons.phone_outlined, 
                obscureText: false, 
                controller: _phoneController, 
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly], 
                isDark: isDark
              ),
              const SizedBox(height: 20),

              _buildLabel('Password', textColor),
              const SizedBox(height: 8),
              _buildTextField(hintText: 'Minimal 8 karakter', icon: Icons.lock_outline, obscureText: _obscurePassword, isPassword: true, controller: _passwordController, isDark: isDark),
              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _daftarSekarang,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: _isLoading 
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Daftar Sekarang', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              ),
              const SizedBox(height: 25),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Sudah punya akun? ', style: TextStyle(color: subtitleColor, fontSize: 13)),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Text('Masuk di sini', style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold, fontSize: 13)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text, Color textColor) {
    return Text(text, style: TextStyle(color: textColor, fontSize: 13, fontWeight: FontWeight.w600));
  }

  Widget _buildTextField({
    required String hintText, 
    required IconData icon, 
    required bool obscureText, 
    bool isPassword = false, 
    TextInputType keyboardType = TextInputType.text, 
    required TextEditingController controller,
    List<TextInputFormatter>? inputFormatters, 
    required bool isDark,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters, 
      style: TextStyle(color: isDark ? Colors.white : Colors.black87), // Teks input dinamis
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: isDark ? Colors.grey.shade500 : Colors.grey.shade400, fontSize: 14),
        prefixIcon: Icon(icon, color: isDark ? Colors.grey.shade400 : Colors.grey.shade500, size: 20),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(obscureText ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: isDark ? Colors.grey.shade400 : Colors.grey.shade400, size: 20),
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              )
            : null,
        filled: true,
        fillColor: isDark ? Colors.grey.shade800 : Colors.grey.shade50,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: isDark ? Colors.grey.shade700 : Colors.grey.shade300)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.blueAccent)),
      ),
    );
  }
}