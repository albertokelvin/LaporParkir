import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:laporparkir/admin/screens/admin_chat_screen.dart';
import '../../pengguna/models/laporan_model.dart';
import '../../pengguna/services/laporan_service.dart';
 

class AdminChatListScreen extends StatefulWidget {
  const AdminChatListScreen({super.key});

  @override
  State<AdminChatListScreen> createState() => _AdminChatListScreenState();
}

class _AdminChatListScreenState extends State<AdminChatListScreen> {
  final LaporanService _laporanService = LaporanService();
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Semua Chat', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text('Pesan masuk dari pelapor terkait laporan parkir liar.', style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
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
                      decoration: InputDecoration(icon: Icon(Icons.search, color: Colors.grey.shade500), hintText: 'Cari nama pelapor...', border: InputBorder.none),
                    ),
                  ),
                ),
                Divider(height: 1, color: Colors.grey.shade200),
                
                StreamBuilder<QuerySnapshot>(
                  stream: _laporanService.getAllLaporanStream(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) return const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()));
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Padding(padding: EdgeInsets.all(40), child: Center(child: Text('Belum ada data chat.')));

                    final filteredDocs = snapshot.data!.docs.where((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      final searchMatch = (data['namaPelapor'] ?? '').toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
                                          doc.id.toLowerCase().contains(_searchQuery.toLowerCase());
                      return searchMatch;
                    }).toList();

                    if (filteredDocs.isEmpty) return const Padding(padding: EdgeInsets.all(40), child: Center(child: Text('Chat tidak ditemukan.')));

                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredDocs.length,
                      separatorBuilder: (context, index) => Divider(height: 1, color: Colors.grey.shade100),
                      itemBuilder: (context, index) {
                        final dataMap = filteredDocs[index].data() as Map<String, dynamic>;
                        final laporan = LaporanModel.fromFirestore(filteredDocs[index]);
                        
                        // --- 1. AMBIL ANGKA JUMLAH PESAN BELUM DIBACA ---
                        // Mengambil field integer dari Firestore, jika kosong default 0
                        int unreadCount = dataMap['unreadCountAdmin'] ?? 0; 
                        
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          leading: CircleAvatar(
                            radius: 25, 
                            backgroundColor: Colors.blue.shade50, 
                            child: const Icon(Icons.person, color: Colors.blueAccent)
                          ),
                          title: Text(
                            laporan.namaPelapor ?? 'Anonim', 
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              'Terkait Laporan: ${laporan.judul ?? '-'}', 
                              maxLines: 1, 
                              overflow: TextOverflow.ellipsis, 
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 13)
                            ),
                          ),
                          // --- 2. TAMPILKAN BADGE ANGKA DI SEBELAH KANAN ---
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (unreadCount > 0)
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  constraints: const BoxConstraints(
                                    minWidth: 24,
                                    minHeight: 24,
                                  ),
                                  decoration: BoxDecoration(
                                    color:  Colors.blueAccent, // Warna merah notifikasi
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(color: Colors.redAccent.withOpacity(0.2), blurRadius: 5, offset: const Offset(0, 2))
                                    ]
                                  ),
                                  child: Center(
                                    child: Text(
                                      unreadCount.toString(), // Angka dinamis dari Firestore (Misal: 2)
                                      style: const TextStyle(
                                        color: Colors.white, 
                                        fontSize: 11, 
                                        fontWeight: FontWeight.bold
                                      ),
                                    ),
                                  ),
                                ),
                              const SizedBox(width: 8),
                              const Icon(Icons.chevron_right, color: Colors.grey),
                            ],
                          ),
                          onTap: () {
                            // --- 3. KETIKA DIKLIK, RESET ANGKA NOTIFIKASI JADI 0 ---
                            if (unreadCount > 0 && laporan.id != null) {
                              FirebaseFirestore.instance
                                  .collection('laporan')
                                  .doc(laporan.id)
                                  .update({'unreadCountAdmin': 0});
                            }

                            Navigator.push(context, MaterialPageRoute(builder: (context) => ChatScreen(
                              laporanId: laporan.id!,
                              namaLawanBicara: laporan.namaPelapor ?? 'Anonim',
                              roleAnda: 'Admin',
                            )));
                          },
                        );
                      },
                    );
                  }
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}