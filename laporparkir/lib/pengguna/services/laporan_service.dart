import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/laporan_model.dart'; // Sesuaikan path

class LaporanService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 1. Tambah Laporan Baru
  Future<void> addLaporan(LaporanModel laporan) async {
    await _firestore.collection('laporan').add(laporan.toMap());
  }

  // 2. Tarik Semua Data Laporan (Untuk Dashboard & Laporan Screen)
  Stream<QuerySnapshot> getAllLaporanStream({int? limit}) {
    Query query = _firestore.collection('laporan').orderBy('createdAt', descending: true);
    if (limit != null) {
      query = query.limit(limit);
    }
    return query.snapshots();
  }

  // 3. Tarik Laporan Favorit Saja
  Stream<QuerySnapshot> getFavoritStream() {
    return _firestore.collection('laporan').where('isFavorite', isEqualTo: true).snapshots();
  }

  // 4. Toggle Status Favorit
  Future<void> toggleFavorite(String laporanId, bool currentStatus) async {
    await _firestore.collection('laporan').doc(laporanId).update({
      'isFavorite': !currentStatus,
    });
  }

  // 5. Tarik Data 1 Laporan Berdasarkan ID (Untuk Detail Screen)
  Stream<DocumentSnapshot> getLaporanByIdStream(String id) {
    return _firestore.collection('laporan').doc(id).snapshots();
  }

  // 6. Hapus Laporan
  Future<void> deleteLaporan(String id) async {
    await _firestore.collection('laporan').doc(id).delete();
  }

  // 7. Update Laporan
  Future<void> updateLaporan(String id, Map<String, dynamic> data) async {
    await _firestore.collection('laporan').doc(id).update(data);
  }
}