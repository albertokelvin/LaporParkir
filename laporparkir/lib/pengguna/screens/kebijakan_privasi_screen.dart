import 'package:flutter/material.dart';

class KebijakanPrivasiScreen extends StatelessWidget {
  const KebijakanPrivasiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subtitleColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    return Scaffold(
      appBar: AppBar(
        elevation: 1,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Kebijakan Privasi',
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Terakhir diperbarui: 1 Juni 2026',
              style: TextStyle(color: isDark ? Colors.grey.shade500 : Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 20),
            Text(
              '1. Pengumpulan Data',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor),
            ),
            const SizedBox(height: 10),
            Text(
              'Aplikasi laporParkir mengumpulkan informasi dasar seperti nama, email, dan nomor telepon saat Anda mendaftar. Saat Anda membuat laporan, kami juga mengumpulkan data lokasi (latitude/longitude) dan gambar yang Anda unggah untuk keperluan verifikasi lapangan.',
              style: TextStyle(height: 1.5, color: subtitleColor),
            ),
            const SizedBox(height: 20),
            Text(
              '2. Penggunaan Data',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor),
            ),
            const SizedBox(height: 10),
            Text(
              'Data yang kami kumpulkan hanya digunakan untuk memproses laporan parkir liar yang Anda kirimkan. Data lokasi Anda sangat penting untuk membantu petugas kami menemukan titik kejadian secara akurat.',
              style: TextStyle(height: 1.5, color: subtitleColor),
            ),
            const SizedBox(height: 20),
            Text(
              '3. Keamanan Informasi',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor),
            ),
            const SizedBox(height: 10),
            Text(
              'Kami menggunakan Firebase Authentication dan infrastruktur *cloud* yang aman untuk memastikan bahwa data probadi dan kata sandi Anda terenkripsi dan terlindungi dari akses yang tidak sah.',
              style: TextStyle(height: 1.5, color: subtitleColor),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}