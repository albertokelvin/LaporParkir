  import 'dart:convert';
  import 'dart:typed_data';
  import 'package:firebase_auth/firebase_auth.dart';
  import 'package:cloud_firestore/cloud_firestore.dart';
  import 'package:laporparkir/auth/models/pengguna_model.dart'; // Sesuaikan path jika berbeda

  class AuthService {
    final FirebaseAuth _auth = FirebaseAuth.instance;
    final FirebaseFirestore _firestore = FirebaseFirestore.instance;

    // 1. Fungsi Register
    Future<void> registerUser(PenggunaModel pengguna, String password) async {
      // Buat akun di Firebase Auth
      UserCredential cred = await _auth.createUserWithEmailAndPassword(
        email: pengguna.email!,
        password: password,
      );
      
      // Ambil UID yang baru tercipta dan masukkan ke model
      pengguna.uid = cred.user!.uid;
      
      // Simpan data lengkap ke koleksi 'users' di Firestore
      await _firestore.collection('users').doc(pengguna.uid).set(pengguna.toMap());
    }

    // 2. Fungsi Login
    Future<void> loginUser(String email, String password) async {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    }

    // 3. Fungsi Logout
    Future<void> logout() async {
      await _auth.signOut();
    }

    // 4. Fungsi Ambil Data Profil Real-time (Untuk Profil Screen)
    Stream<DocumentSnapshot> getCurrentUserStream() {
      User? user = _auth.currentUser;
      if (user != null) {
        return _firestore.collection('users').doc(user.uid).snapshots();
      }
      throw Exception("Tidak ada user yang sedang login");
    }

    // 5. Fungsi Update Profil
    Future<void> updateProfile(String nama, String phone) async {
      User? user = _auth.currentUser;
      if (user != null) {
        await _firestore.collection('users').doc(user.uid).update({
          'namaLengkap': nama,
          'nomorTelepon': phone,
        });
      }
    }

    // 6. Fungsi Ganti Password (Membutuhkan re-autentikasi keamanan)
    Future<void> changePassword(String oldPassword, String newPassword) async {
      User? user = _auth.currentUser;
      if (user != null && user.email != null) {
        // Firebase mewajibkan user login ulang sebelum ganti password demi keamanan
        AuthCredential credential = EmailAuthProvider.credential(
          email: user.email!,
          password: oldPassword,
        );
        await user.reauthenticateWithCredential(credential);
        await user.updatePassword(newPassword);
      }
    }

    // Fungsi update profil dengan Base64
    Future<void> updateProfilePictureBase64(Uint8List imageBytes) async {
      User? user = _auth.currentUser;
      if (user == null) return;

      // Ubah bytes gambar menjadi String Base64
      String base64Image = base64Encode(imageBytes);

      // Simpan String Base64 langsung ke Firestore
      await _firestore.collection('users').doc(user.uid).update({
        'fotoUrl': base64Image, // Menyimpan string base64 di field fotoUrl
      });
    }
  }