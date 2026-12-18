import 'package:flutter/material.dart';
// Catatan: Mengimpor package Firebase Auth dan menyembunyikan (hide) class 'AuthProvider' 
// bawaan Firebase agar tidak bentrok dengan nama class AuthProvider milik kita sendiri.
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;

class AuthProvider extends ChangeNotifier {
  // Catatan: Instance singleton Firebase Auth untuk menangani semua operasi autentikasi backend.
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Catatan: Menyimpan objek User dari Firebase sebagai sumber kebenaran (source of truth) utama status akun.
  User? _user;

  // Catatan: Penambahan state '_isLoading' dan '_errorMessage' untuk manajemen UI 
  // (menampilkan indikator loading dan pesan error yang ramah pengguna di layar login/register).
  bool _isLoading = false;
  String? _errorMessage;

  // Catatan: Getter untuk mengakses data pengguna yang sedang login.
  User? get user => _user;

  // Catatan: 'isAuthenticated' kini bersifat dinamis; bernilai true jika objek '_user' tidak null.
  bool get isAuthenticated => _user != null;

  // Catatan: Mengembalikan null karena pengelolaan token (refresh/storage) sudah ditangani 
  // secara otomatis di latar belakang oleh SDK Firebase Auth.
  String? get token => null;

  // Catatan: Getter untuk memantau status loading dan error dari UI.
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Catatan: Fungsi setter yang dipanggil oleh listener 'authStateChanges()' di main.dart
  // untuk mensinkronkan status pengguna secara realtime saat status login/logout berubah.
  void setUser(User? user) {
    _user = user;
    notifyListeners();
  }

  // Catatan: Fitur baru untuk pendaftaran akun baru ke Firebase Auth menggunakan Email & Password.
  Future<bool> register(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      _user = cred.user;
      return true;
    } on FirebaseAuthException catch (e) {
      // Catatan: Menangkap error spesifik Firebase dan mengonversinya menjadi pesan lokal/bahasa Indonesia.
      _errorMessage = _pesanError(e.code);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Catatan: Menggantikan fungsi login dummy sebelumnya dengan autentikasi riil menggunakan Firebase.
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      _user = cred.user;
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _pesanError(e.code);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Catatan: Fungsi logout diubah menjadi 'async' untuk memanggil '_auth.signOut()'.
  // Pembaharuan state '_user' menjadi null akan ditangani secara otomatis oleh listener 'authStateChanges()'.
  Future<void> logout() async {
    await _auth.signOut();
  }

  // Catatan: Helper method privat untuk memetakan error code teknis dari Firebase Auth 
  // menjadi pesan kesalahan yang lebih mudah dipahami oleh pengguna (User-Friendly Error Message).
  String _pesanError(String code) {
    if (code == 'user-not-found' || code == 'invalid-credential') {
      return 'Email atau password salah.';
    }
    if (code == 'email-already-in-use') return 'Email sudah dipakai.';
    if (code == 'weak-password') return 'Password min 6 karakter.';
    if (code == 'invalid-email') return 'Format email salah.';
    if (code == 'configuration-not-found') {
      return 'Auth belum aktif di Console: enable Email/Password dulu.';
    }
    if (code == 'network-request-failed') {
      return 'Tidak ada koneksi internet.';
    }
    return 'Gagal ($code).';
  }
}