import 'package:cloud_firestore/cloud_firestore.dart';

class PenggunaModel {
  String? uid;
  String? namaLengkap;
  String? email;
  String? nomorTelepon;
  String? role;
  String? fotoUrl;
  DateTime? createdAt;

  PenggunaModel({
    this.uid,
    this.namaLengkap,
    this.email,
    this.nomorTelepon,
    this.role = 'pengguna', // Default selalu 'pengguna' saat register
    this.fotoUrl = '',
    this.createdAt,
  });

  // Fungsi untuk membaca data dari Firestore
  factory PenggunaModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return PenggunaModel(
      uid: data['uid'],
      namaLengkap: data['namaLengkap'] ?? 'Pengguna',
      email: data['email'] ?? '',
      nomorTelepon: data['nomorTelepon'] ?? '-',
      role: data['role'] ?? 'pengguna',
      fotoUrl: data['fotoUrl'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  // Fungsi untuk membungkus data sebelum dikirim ke Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'namaLengkap': namaLengkap,
      'email': email,
      'nomorTelepon': nomorTelepon,
      'role': role,
      'fotoUrl': fotoUrl,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}