import 'package:flutter/foundation.dart';

import '../data/models/user_model.dart';
import '../data/services/local_storage_service.dart';
import '../data/services/mock_service.dart';

/// Enum status proses auth — dipakai UI untuk tampilkan loading/error/idle.
enum AuthStatus { idle, loading, authenticated, error }

/// Provider untuk state autentikasi pengguna.
///
/// Tanggung jawab:
/// 1. Login   → validasi kredensial via [MockService], simpan user ke [LocalStorageService].
/// 2. Restore → baca sesi tersimpan saat app pertama dibuka.
/// 3. Logout  → bersihkan state dan storage.
///
/// Cara pakai di widget:
/// ```dart
/// // Baca state (rebuild saat berubah)
/// final auth = context.watch<AuthProvider>();
/// if (auth.isAuthenticated) { ... }
///
/// // Aksi (tidak perlu rebuild)
/// context.read<AuthProvider>().login(email: '...', password: '...');
/// ```

class AuthProvider extends ChangeNotifier {
  // ── Dependencies ─────────────────────────────────────────────────────────────
  final MockService _mockService = MockService.instance;
  final LocalStorageService _localStorage = LocalStorageService.instance;

  // ── State ────────────────────────────────────────────────────────────────────
  AuthStatus _status = AuthStatus.idle;
  UserModel? _currentUser;
  String? _errorMessage;

  // ── Getters (public API untuk UI) ────────────────────────────────────────────

  AuthStatus get status => _status;
  UserModel? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;

  bool get isAuthenticated =>
      _status == AuthStatus.authenticated && _currentUser != null;
  bool get isLoading => _status == AuthStatus.loading;
  bool get hasError => _status == AuthStatus.error;

  /// Apakah user yang login punya hak edit artikel?
  bool get canEdit => _currentUser?.canEdit ?? false;

  // ── Session Restore ───────────────────────────────────────────────────────────

  /// Dipanggil SEKALI saat app pertama dibuka (dari [main.dart] atau root widget).
  ///
  /// Mengecek apakah ada sesi tersimpan di SharedPreferences.
  /// Jika ada → set status [authenticated] tanpa perlu login ulang.
  /// Jika tidak → tetap [idle], user akan diarahkan ke halaman login.
  Future<void> tryRestoreSession() async {
    // Jangan override state yang sedang loading
    if (_status == AuthStatus.loading) return;

    final savedUser = _localStorage.getUser();
    if (savedUser != null && _localStorage.isLoggedIn) {
      _currentUser = savedUser;
      _setStatus(AuthStatus.authenticated);
    }
    // Tidak perlu notifyListeners di sini karena _setStatus sudah melakukannya
  }

  // ── Login ─────────────────────────────────────────────────────────────────────

  /// Login dengan [email] dan [password].
  ///
  /// Flow:
  /// 1. Set status → [loading]
  /// 2. Panggil [MockService.login()]
  /// 3. Sukses → simpan user ke [LocalStorageService], set [authenticated]
  /// 4. Gagal  → set [error] dengan pesan dari exception
  Future<void> login({required String email, required String password}) async {
    _clearError();
    _setStatus(AuthStatus.loading);

    try {
      final user = await _mockService.login(email: email, password: password);

      // Simpan ke local storage untuk restore sesi nanti
      await _localStorage.saveUser(user);

      _currentUser = user;
      _setStatus(AuthStatus.authenticated);
    } on InvalidCredentialsException catch (e) {
      _errorMessage = e.message;
      _setStatus(AuthStatus.error);
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan. Silakan coba lagi.';
      _setStatus(AuthStatus.error);
    }
  }

  // ── Logout ────────────────────────────────────────────────────────────────────

  /// Logout: bersihkan state dan hapus sesi dari storage.
  Future<void> logout() async {
    await _localStorage.clearSession();
    _currentUser = null;
    _errorMessage = null;
    _setStatus(AuthStatus.idle);
  }

  // ── Error Handling ────────────────────────────────────────────────────────────

  /// Reset error state — dipanggil saat user mulai mengetik ulang di form login.
  void clearError() {
    _clearError();
    notifyListeners();
  }

  // ── Private Helpers ───────────────────────────────────────────────────────────

  void _setStatus(AuthStatus status) {
    _status = status;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    _status = AuthStatus.idle;
  }

  @override
  String toString() =>
      'AuthProvider(status: $_status, user: ${_currentUser?.name})';
}
