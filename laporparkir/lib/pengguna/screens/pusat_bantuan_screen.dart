import 'package:flutter/material.dart';

class PusatBantuanScreen extends StatelessWidget {
  const PusatBantuanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final borderColor = isDark ? Colors.grey.shade800 : Colors.grey.shade200;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Pusat Bantuan',
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Paling Sering Ditanyakan (FAQ)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor),
            ),
            const SizedBox(height: 15),
            _buildFaqItem(
              'Bagaimana cara membuat laporan?',
              'Ketuk tombol (+) biru di tengah bawah layar beranda Anda. Isi detail lokasi kejadian, deskripsi, dan unggah foto bukti kendaraan yang parkir sembarangan. Pastikan GPS perangkat Anda menyala.',
              isDark, cardColor, borderColor
            ),
            _buildFaqItem(
              'Apakah identitas saya disembunyikan?',
              'Saat ini laporan dikirimkan beserta nama pelapor untuk keperluan validasi admin. Namun, data Anda tidak akan dibagikan kepada pelanggar.',
              isDark, cardColor, borderColor
            ),
            _buildFaqItem(
              'Berapa lama laporan diproses?',
              'Laporan biasanya akan ditinjau oleh admin dalam waktu 1x24 jam. Jika valid, statusnya akan berubah menjadi "Diproses" dan petugas akan diterjunkan.',
              isDark, cardColor, borderColor
            ),
            const SizedBox(height: 30),
            Text(
              'Hubungi Kami',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor),
            ),
            const SizedBox(height: 15),
            Card(
              elevation: 0,
              color: cardColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: BorderSide(color: borderColor)),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.email_outlined, color: Colors.blueAccent),
                    title: Text('Email Support', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: textColor)),
                    subtitle: Text('bantuan@laporparkir.com', style: TextStyle(fontSize: 12, color: isDark ? Colors.grey.shade400 : Colors.grey.shade600)),
                    trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                    onTap: () {},
                  ),
                  Divider(height: 1, indent: 60, color: borderColor),
                  ListTile(
                    leading: const Icon(Icons.location_city_outlined, color: Colors.blueAccent),
                    title: Text('Kantor Operasional', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: textColor)),
                    subtitle: Text('Palembang, Sumatera Selatan', style: TextStyle(fontSize: 12, color: isDark ? Colors.grey.shade400 : Colors.grey.shade600)),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildFaqItem(String question, String answer, bool isDark, Color cardColor, Color borderColor) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: borderColor),
      ),
      color: cardColor,
      child: ExpansionTile(
        title: Text(
          question,
          style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14, color: isDark ? Colors.white : Colors.black87),
        ),
        iconColor: Colors.blueAccent,
        collapsedIconColor: isDark ? Colors.grey.shade400 : Colors.grey,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 15, right: 15, bottom: 15),
            child: Text(
              answer,
              style: TextStyle(color: isDark ? Colors.grey.shade400 : Colors.grey.shade600, height: 1.5, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}