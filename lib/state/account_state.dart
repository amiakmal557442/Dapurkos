import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user.dart';
import '../services/notification_service.dart';

class AccountState extends ChangeNotifier {
  AccountState({
    User? seedAccount,
    auth.FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  })  : _auth = firebaseAuth ?? auth.FirebaseAuth.instance,
        _db = firestore ?? FirebaseFirestore.instance,
        _currentUser = seedAccount;

  final auth.FirebaseAuth _auth;
  final FirebaseFirestore _db;

  User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  final List<String> _activities = [];

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get uid => _auth.currentUser?.uid;

  List<String> get activities => List.unmodifiable(_activities);

  List<User> get accounts =>
      _currentUser == null ? [] : [_currentUser!];

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  String _firebaseError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Email sudah terdaftar.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah.';
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Email atau kata sandi salah.';
      case 'network-request-failed':
        return 'Periksa koneksi internet.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti.';
      default:
        return 'Terjadi kesalahan. Silakan coba lagi.';
    }
  }

  Future<void> restoreSession() async {
    final firebaseUser = _auth.currentUser;

    if (firebaseUser == null) {
      _currentUser = null;
      notifyListeners();
      return;
    }

    try {
      final doc = await _db
          .collection('users')
          .doc(firebaseUser.uid)
          .get();

      final data = doc.data();

      if (data == null) {
        _currentUser = null;
        await _auth.signOut();
        return;
      }

      _currentUser = User(
        name: data['name'] ?? '',
        nim: data['nim'] ?? '',
        email: data['email'] ?? firebaseUser.email ?? '',
        password: '',
        age: (data['age'] as num?)?.toInt() ?? 20,
        role: data['role'] ?? 'Mahasiswa',
      );

      // Daftarkan FCM Token untuk sesi login yang dipulihkan.
      await NotificationService.instance.registerToken(
        firebaseUser.uid,
      );
    } catch (e) {
      debugPrint('Gagal memulihkan sesi: $e');
      _currentUser = null;
      _errorMessage = 'Gagal memuat profil pengguna.';
    } finally {
      notifyListeners();
    }
  }

  Future<bool> register(User user) async {
    if (_isLoading) return false;

    _errorMessage = null;
    _setLoading(true);

    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: user.email.trim(),
        password: user.password,
      );

      final firebaseUser = credential.user;

      if (firebaseUser == null) {
        _errorMessage = 'Gagal membuat akun.';
        return false;
      }

      await _db.collection('users').doc(firebaseUser.uid).set({
        'name': user.name,
        'nim': user.nim,
        'email': user.email.trim(),
        'age': user.age,
        'role': 'Mahasiswa',
        'createdAt': FieldValue.serverTimestamp(),
      });

      await _auth.signOut();
      return true;
    } on auth.FirebaseAuthException catch (e) {
      _errorMessage = _firebaseError(e.code);
      return false;
    } catch (e) {
      _errorMessage = 'Gagal menyimpan profil: $e';
      await _auth.signOut();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> login(String email, String password) async {
    if (_isLoading) return false;

    _errorMessage = null;
    _setLoading(true);

    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final firebaseUser = credential.user;

      if (firebaseUser == null) {
        _errorMessage = 'Login gagal.';
        return false;
      }

      final doc = await _db
          .collection('users')
          .doc(firebaseUser.uid)
          .get();

      final data = doc.data();

      if (data == null) {
        await _auth.signOut();
        _errorMessage = 'Profil pengguna tidak ditemukan.';
        return false;
      }

      _currentUser = User(
        name: data['name'] ?? '',
        nim: data['nim'] ?? '',
        email: data['email'] ?? firebaseUser.email ?? '',
        password: '',
        age: (data['age'] as num?)?.toInt() ?? 20,
        role: data['role'] ?? 'Mahasiswa',
      );

      _addActivity('Login berhasil');

      // Ambil dan simpan FCM Token setelah login.
      await NotificationService.instance.registerToken(
        firebaseUser.uid,
      );

      return true;
    } on auth.FirebaseAuthException catch (e) {
      _errorMessage = _firebaseError(e.code);
      return false;
    } catch (e) {
      _errorMessage = 'Gagal memuat profil: $e';
      await _auth.signOut();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    NotificationService.instance.clearUser();

    await _auth.signOut();

    _currentUser = null;
    _activities.clear();
    _errorMessage = null;

    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    required int age,
  }) async {
    final firebaseUser = _auth.currentUser;

    if (_currentUser == null || firebaseUser == null) return;

    await _db.collection('users').doc(firebaseUser.uid).update({
      'name': name.trim(),
      'age': age,
    });

    _currentUser = _currentUser!.copyWith(
      name: name.trim(),
      age: age,
    );

    _addActivity('Profil diperbarui');
    notifyListeners();
  }

  void logCustomActivity(String message) {
    _addActivity(message);
    notifyListeners();
  }

  void _addActivity(String message) {
    final now = DateTime.now();

    _activities.insert(0, '${now.toString()} - $message');

    if (_activities.length > 30) {
      _activities.removeLast();
    }
  }
}