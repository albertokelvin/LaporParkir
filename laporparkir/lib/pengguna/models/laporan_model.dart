import 'package:cloud_firestore/cloud_firestore.dart';

class LaporanModel {
  String? id;
  String? judul;
  String? kategori;
  String? deskripsi;
  String? alamatLokasi;
  String? latitude;
  String? longitude;
  String? fotoBuktiUrl;
  String? status;
  bool isFavorite;
  DateTime? createdAt;
  
  // --- TAMBAHAN BARU ---
  String? pelaporId;
  String? namaPelapor;

  LaporanModel({
    this.id,
    this.judul,
    this.kategori,
    this.deskripsi,
    this.alamatLokasi,
    this.latitude,
    this.longitude,
    this.fotoBuktiUrl,
    this.status,
    this.isFavorite = false,
    this.createdAt,
    this.pelaporId, // Tambahan
    this.namaPelapor, // Tambahan
  });

  factory LaporanModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return LaporanModel(
      id: doc.id,
      judul: data['judul'],
      kategori: data['kategori'],
      deskripsi: data['deskripsi'],
      alamatLokasi: data['alamatLokasi'],
      latitude: data['latitude'],
      longitude: data['longitude'],
      fotoBuktiUrl: data['fotoBuktiUrl'],
      status: data['status'] ?? 'Menunggu',
      isFavorite: data['isFavorite'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      pelaporId: data['pelaporId'], // Tambahan
      namaPelapor: data['namaPelapor'], // Tambahan
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'judul': judul,
      'kategori': kategori,
      'deskripsi': deskripsi,
      'alamatLokasi': alamatLokasi,
      'latitude': latitude,
      'longitude': longitude,
      'fotoBuktiUrl': fotoBuktiUrl,
      'status': status ?? 'Diproses',
      'isFavorite': isFavorite,
      'createdAt': FieldValue.serverTimestamp(),
      'pelaporId': pelaporId, // Tambahan
      'namaPelapor': namaPelapor, // Tambahan
    };
  }
}