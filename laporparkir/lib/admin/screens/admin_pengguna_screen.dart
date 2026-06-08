import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminPenggunaScreen extends StatefulWidget {
  const AdminPenggunaScreen({super.key});

  @override
  State<AdminPenggunaScreen> createState() => _AdminPenggunaScreenState();
}

class _AdminPenggunaScreenState extends State<AdminPenggunaScreen> {
  String _searchQuery = '';

  // Fungsi toggle blokir akun
  Future<void> _toggleBlokir(String uid, bool currentStatus) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'isBlocked': !currentStatus,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(!currentStatus ? 'Akun berhasil diblokir.' : 'Blokir akun dibuka.'), backgroundColor: !currentStatus ? Colors.red : Colors.green),
        );
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal memperbarui: $e')));
    }
  }

  // Dialog Konfirmasi
  void _konfirmasiBlokir(BuildContext context, String uid, String nama, bool isCurrentlyBlocked) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          title: Text(isCurrentlyBlocked ? 'Buka Blokir?' : 'Blokir Pengguna?', style: const TextStyle(fontWeight: FontWeight.bold)),
          content: Text(isCurrentlyBlocked 
            ? 'Apakah Anda yakin ingin membuka blokir akun $nama? Pengguna akan dapat melapor kembali.'
            : 'Apakah Anda yakin ingin memblokir akun $nama? Pengguna yang diblokir karena informasi palsu tidak dapat mengirim laporan lagi.'),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal', style: TextStyle(color: Colors.grey))),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                _toggleBlokir(uid, isCurrentlyBlocked);
              },
              style: ElevatedButton.styleFrom(backgroundColor: isCurrentlyBlocked ? Colors.green : Colors.redAccent),
              child: Text(isCurrentlyBlocked ? 'Buka Blokir' : 'Blokir', style: const TextStyle(color: Colors.white)),
            ),
          ],
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = MediaQuery.of(context).size.width >= 850;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Data Pengguna', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text('Kelola informasi akun pengguna dan kontrol akses.', style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
          const SizedBox(height: 30),
          
          Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.grey.shade200)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(10)),
                    child: TextField(
                      onChanged: (value) => setState(() => _searchQuery = value),
                      decoration: InputDecoration(icon: Icon(Icons.search, color: Colors.grey.shade500), hintText: 'Cari nama atau email...', border: InputBorder.none),
                    ),
                  ),
                ),
                Divider(height: 1, color: Colors.grey.shade200),
                
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('users').snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) return const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()));
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Padding(padding: EdgeInsets.all(40), child: Center(child: Text('Belum ada data pengguna.')));

                    final filteredDocs = snapshot.data!.docs.where((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      final searchMatch = (data['namaLengkap'] ?? '').toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
                                          (data['email'] ?? '').toString().toLowerCase().contains(_searchQuery.toLowerCase());
                      return searchMatch;
                    }).toList();

                    if (filteredDocs.isEmpty) return const Padding(padding: EdgeInsets.all(40), child: Center(child: Text('Pengguna tidak ditemukan.')));

                    if (!isDesktop) return _buildMobileList(filteredDocs);
                    return _buildDesktopTable(filteredDocs);
                  }
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildDesktopTable(List<QueryDocumentSnapshot> docs) {
    return SizedBox(
      width: double.infinity,
      child: DataTable(
        horizontalMargin: 20, columnSpacing: 20,
        headingTextStyle: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.bold, fontSize: 12),
        columns: const [
          DataColumn(label: Text('PENGGUNA')), DataColumn(label: Text('EMAIL')),
          DataColumn(label: Text('NO. TELEPON')), DataColumn(label: Text('STATUS')),
          DataColumn(label: Text('AKSI')),
        ],
        rows: docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          String uid = doc.id;
          String nama = data['namaLengkap'] ?? 'Pengguna';
          bool isBlocked = data['isBlocked'] ?? false;

          return DataRow(
            cells: [
              DataCell(Text(nama, style: const TextStyle(fontWeight: FontWeight.bold))),
              DataCell(Text(data['email'] ?? '-')),
              DataCell(Text(data['nomorTelepon'] ?? '-')),
              DataCell(
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: isBlocked ? Colors.red.shade50 : Colors.green.shade50, borderRadius: BorderRadius.circular(20), border: Border.all(color: isBlocked ? Colors.red.shade200 : Colors.green.shade200)),
                  child: Text(isBlocked ? 'Diblokir' : 'Aktif', style: TextStyle(color: isBlocked ? Colors.red.shade700 : Colors.green.shade700, fontSize: 12, fontWeight: FontWeight.bold)),
                )
              ),
              DataCell(
                TextButton.icon(
                  onPressed: () => _konfirmasiBlokir(context, uid, nama, isBlocked),
                  icon: Icon(isBlocked ? Icons.lock_open : Icons.block, color: isBlocked ? Colors.green : Colors.redAccent, size: 16),
                  label: Text(isBlocked ? 'Buka Blokir' : 'Blokir', style: TextStyle(color: isBlocked ? Colors.green : Colors.redAccent)),
                )
              ),
            ]
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMobileList(List<QueryDocumentSnapshot> docs) {
    return ListView.separated(
      shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: docs.length,
      separatorBuilder: (context, index) => Divider(height: 1, color: Colors.grey.shade200),
      itemBuilder: (context, index) {
        final data = docs[index].data() as Map<String, dynamic>;
        String uid = docs[index].id;
        String nama = data['namaLengkap'] ?? 'Pengguna';
        bool isBlocked = data['isBlocked'] ?? false;

        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          leading: CircleAvatar(backgroundColor: Colors.blue.shade50, child: const Icon(Icons.person, color: Colors.blueAccent)),
          title: Text(nama, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(data['email'] ?? '-', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
              const SizedBox(height: 4),
              Text(isBlocked ? 'Status: Diblokir' : 'Status: Aktif', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: isBlocked ? Colors.red : Colors.green)),
            ],
          ),
          trailing: IconButton(
            icon: Icon(isBlocked ? Icons.lock_open : Icons.block, color: isBlocked ? Colors.green : Colors.redAccent),
            onPressed: () => _konfirmasiBlokir(context, uid, nama, isBlocked),
          ),
        );
      },
    );
  }
}