import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  StreamSubscription<User?>? _authSubscription;
  User? _user;
  bool _isLoading = false;
  bool _isRegistering = false;
  String? _errorMessage;
  bool _isDisposed = false;

  // Realtime status session
  AuthProvider() {
    _authSubscription = _auth.authStateChanges().listen((User? user) {
      if (_isRegistering) return;
      _user = user;
      _safeNotifyListeners();
    });
  }

  User? get user => _user;
  bool get isAuthenticated => !_isRegistering && _user != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void _safeNotifyListeners() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  Future<bool> register(String email, String password) async {
    _isLoading = true;
    _isRegistering = true;
    _errorMessage = null;
    _safeNotifyListeners();
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      // Sign out agar setelah register tidak langsung masuk ke halaman utama
      await _auth.signOut();
      _user = null;
      return true;
    } on FirebaseAuthException catch (e) {
      _user = null;
      _errorMessage = _pesanError(e.code);
      return false;
    } catch (e) {
      _user = null;
      _errorMessage = 'Terjadi kesalahan saat registrasi.';
      return false;
    } finally {
      _isRegistering = false;
      _isLoading = false;
      _safeNotifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    _safeNotifyListeners();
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
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat login.';
      return false;
    } finally {
      _isLoading = false;
      _safeNotifyListeners();
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    _user = null;
    _safeNotifyListeners();
  }

  String _pesanError(String code) {
    if (code == 'user-not-found' || code == 'invalid-credential') {
      return 'Email atau Password salah.';
    }
    if (code == 'email-already-in-use') return 'Email sudah terpakai.';
    if (code == 'weak-password') return 'Password minimal 6 karakter.';
    if (code == 'invalid-email') return 'Format Email tidak valid.';
    if (code == 'network-request-failed') return 'Tidak ada koneksi internet.';
    return 'Gagal ($code)';
  }

  @override
  void dispose() {
    _isDisposed = true;
    _authSubscription?.cancel();
    super.dispose();
  }
}
