import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:laporparkir/admin/screens/admin_layout_screen.dart';
import '../services/auth_service.dart';
import 'register_screen.dart';
import '../../main.dart'; 


class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _authService = AuthService();
  
  bool _obscurePassword = true;
  bool _ingatSaya = false;
  bool _isLoading = false;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  Future<void> _login() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email dan Password tidak boleh kosong.')));
      return;
    }

    // --- LOGIKA KHUSUS ADMIN ---
    if (_emailController.text.trim() == 'admin@gmail.com' && _passwordController.text == 'admin123') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const AdminLayout()), 
      );
      return; 
    }
    // ---------------------------

    setState(() => _isLoading = true);

    try {
      await _authService.loginUser(_emailController.text.trim(), _passwordController.text.trim());
      
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainPenggunaScreen()),
      );

    } on FirebaseAuthException catch (e) {
      String pesanError = 'Login gagal. Coba lagi.';
      if (e.code == 'user-not-found' || e.code == 'wrong-password' || e.code == 'invalid-credential') {
        pesanError = 'Email atau password salah.';
      }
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
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  height: 80, width: 80,
                  decoration: BoxDecoration(color: Colors.blueAccent, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.blueAccent.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))]),
                  child: const Icon(Icons.note_add_outlined, color: Colors.white, size: 40),
                ),
                const SizedBox(height: 25),
                Text('Selamat Datang', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: textColor)),
                const SizedBox(height: 8),
                Text('Silakan masuk untuk melaporkan parkir liar', style: TextStyle(fontSize: 14, color: subtitleColor)),
                const SizedBox(height: 40),

                _buildLabel('Email / Username', textColor),
                const SizedBox(height: 8),
                _buildTextField(hintText: 'budi@example.com', icon: Icons.email_outlined, obscureText: false, controller: _emailController, isDark: isDark),
                const SizedBox(height: 20),

                _buildLabel('Password', textColor),
                const SizedBox(height: 8),
                _buildTextField(hintText: '••••••••••••', icon: Icons.lock_outline, obscureText: _obscurePassword, isPassword: true, controller: _passwordController, isDark: isDark),
                const SizedBox(height: 15),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        SizedBox(
                          height: 24, width: 24,
                          child: Checkbox(
                            value: _ingatSaya,
                            onChanged: (val) => setState(() => _ingatSaya = val ?? false),
                            activeColor: isDark ? Colors.blueAccent : Colors.grey.shade800,
                            checkColor: Colors.white,
                            side: BorderSide(color: isDark ? Colors.grey.shade500 : Colors.grey.shade700),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('Ingat saya', style: TextStyle(color: isDark ? Colors.grey.shade300 : Colors.grey.shade700, fontSize: 13)),
                      ],
                    ),
                    TextButton(
                      onPressed: () {},
                      style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                      child: const Text('Lupa Password?', style: TextStyle(color: Colors.blueAccent, fontSize: 13, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _login,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0),
                    child: _isLoading 
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Masuk', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 25),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Belum punya akun? ', style: TextStyle(color: subtitleColor, fontSize: 13)),
                    GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const RegisterScreen())),
                      child: const Text('Daftar sekarang', style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold, fontSize: 13)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text, Color textColor) {
    return Align(alignment: Alignment.centerLeft, child: Text(text, style: TextStyle(color: textColor, fontSize: 13, fontWeight: FontWeight.w600)));
  }

  Widget _buildTextField({required String hintText, required IconData icon, required bool obscureText, bool isPassword = false, required TextEditingController controller, required bool isDark}) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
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