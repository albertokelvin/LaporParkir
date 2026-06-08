import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ChatScreen extends StatefulWidget {
  final String laporanId; // Wajib ditambahkan agar tahu chat untuk laporan mana
  final String namaLawanBicara;
  final String roleAnda; // 'Admin' atau 'Pelapor'

  const ChatScreen({
    super.key,
    required this.laporanId,
    required this.namaLawanBicara,
    required this.roleAnda,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _pesanController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // Fungsi untuk mengirim pesan ke Firestore
  Future<void> _kirimPesan() async {
    final text = _pesanController.text.trim();
    if (text.isEmpty) return;

    _pesanController.clear();

    try {
      // 1. Menyimpan pesan ke sub-koleksi 'pesan' di dalam dokumen laporan terkait
      await FirebaseFirestore.instance
          .collection('laporan')
          .doc(widget.laporanId)
          .collection('pesan')
          .add({
        'text': text,
        'pengirim': widget.roleAnda, // Menyimpan siapa yang mengirim (Admin / Pelapor)
        'timestamp': FieldValue.serverTimestamp(), // Waktu server Firebase
      });

      // 2. LOGIKA NOTIFIKASI: Jika yang mengirim adalah Pelapor, 
      // tambahkan angka notifikasi (+1) untuk Admin
      if (widget.roleAnda == 'Pelapor') {
        await FirebaseFirestore.instance
            .collection('laporan')
            .doc(widget.laporanId)
            .update({
          'unreadCountAdmin': FieldValue.increment(1),
        });
      }
      
      // Otomatis scroll ke paling bawah setelah mengirim pesan
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0.0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengirim pesan: $e'), backgroundColor: Colors.red),
      );
    }
  }

  // Helper untuk memformat waktu dari Timestamp Firebase
  String _formatWaktu(Timestamp? timestamp) {
    if (timestamp == null) return 'Mengirim...';
    DateTime date = timestamp.toDate();
    String hour = date.hour.toString().padLeft(2, '0');
    String minute = date.minute.toString().padLeft(2, '0');
    return "$hour:$minute";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.blue.shade100,
              child: const Icon(Icons.person, color: Colors.blue),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.namaLawanBicara, style: const TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.bold)),
                Text(widget.roleAnda == 'Admin' ? 'Pelapor' : 'Admin ParkirLapor', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // AREA DAFTAR PESAN (REAL-TIME FIRESTORE)
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('laporan')
                  .doc(widget.laporanId)
                  .collection('pesan')
                  .orderBy('timestamp', descending: true) // Urutkan dari yang terbaru
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text('Belum ada pesan. Mulai percakapan sekarang.', style: TextStyle(color: Colors.grey)),
                  );
                }

                final docs = snapshot.data!.docs;

                return ListView.builder(
                  controller: _scrollController,
                  reverse: true, // Membalik list agar pesan baru ada di bawah
                  padding: const EdgeInsets.all(20),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final pesan = docs[index].data() as Map<String, dynamic>;
                    
                    // Cek apakah pesan ini dikirim oleh role yang sedang login
                    final bool isMe = pesan['pengirim'] == widget.roleAnda;
                    final String waktu = _formatWaktu(pesan['timestamp'] as Timestamp?);

                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 15),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                        decoration: BoxDecoration(
                          color: isMe ? const Color(0xFF2563EB) : Colors.white,
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(15),
                            topRight: const Radius.circular(15),
                            bottomLeft: isMe ? const Radius.circular(15) : const Radius.circular(0),
                            bottomRight: isMe ? const Radius.circular(0) : const Radius.circular(15),
                          ),
                          border: isMe ? null : Border.all(color: Colors.grey.shade300),
                        ),
                        child: Column(
                          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                          children: [
                            Text(pesan['text'] ?? '', style: TextStyle(color: isMe ? Colors.white : Colors.black87, fontSize: 14)),
                            const SizedBox(height: 5),
                            Text(waktu, style: TextStyle(color: isMe ? Colors.white70 : Colors.grey.shade500, fontSize: 10)),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          
          // AREA INPUT PESAN
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, -3))]
            ),
            child: SafeArea(
              child: Row(
                children: [
                  IconButton(icon: Icon(Icons.attach_file, color: Colors.grey.shade600), onPressed: () {}),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(20)),
                      child: TextField(
                        controller: _pesanController,
                        decoration: const InputDecoration(hintText: 'Ketik pesan...', border: InputBorder.none),
                        onSubmitted: (_) => _kirimPesan(), // Bisa kirim pakai tombol Enter/Done di keyboard
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  CircleAvatar(
                    backgroundColor: const Color(0xFF2563EB),
                    child: IconButton(icon: const Icon(Icons.send, color: Colors.white, size: 18), onPressed: _kirimPesan),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}