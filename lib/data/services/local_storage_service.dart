import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';

/// Wrapper SharedPreferences untuk menyimpan dan membaca sesi login.
///
/// Semua key disentralisasi sebagai konstanta private agar tidak tersebar
/// di seluruh codebase dan mudah diubah tanpa risiko typo.
///
/// Penggunaan:
/// ```dart
/// final storage = LocalStorageService.instance;
/// await storage.init();                        // panggil sekali di main()
///
/// await storage.saveUser(userModel);           // setelah login berhasil
/// final user = await storage.getUser();        // restore sesi saat app dibuka
/// await storage.clearSession();               // saat logout
/// ```

class LocalStorageService {
  LocalStorageService._();
  static final LocalStorageService instance = LocalStorageService._();

  SharedPreferences? _prefs;

  // ── Storage Keys ─────────────────────────────────────────────────────────────

  static const _keyUser = 'ky_wiki_user'; // JSON string UserModel
  static const _keyIsLoggedIn = 'ky_wiki_logged_in'; // bool
  static const _keyLastRoute = 'ky_wiki_last_route'; // String path terakhir

  // ── Inisialisasi ─────────────────────────────────────────────────────────────

  /// Harus dipanggil sekali di [main()] sebelum runApp().
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// Internal getter — lempar error deskriptif jika belum di-init.
  SharedPreferences get _p {
    assert(
      _prefs != null,
      'LocalStorageService belum di-init. '
      'Panggil await LocalStorageService.instance.init() di main() terlebih dahulu.',
    );
    return _prefs!;
  }

  // ── Session: User ─────────────────────────────────────────────────────────────

  /// Simpan [user] ke penyimpanan lokal setelah login berhasil.
  Future<void> saveUser(UserModel user) async {
    final jsonString = jsonEncode(user.toJson());
    await _p.setString(_keyUser, jsonString);
    await _p.setBool(_keyIsLoggedIn, true);
  }

  /// Baca user yang tersimpan. Kembalikan `null` jika belum login / data korup.
  UserModel? getUser() {
    final jsonString = _p.getString(_keyUser);
    if (jsonString == null || jsonString.isEmpty) return null;

    try {
      final Map<String, dynamic> decoded = jsonDecode(jsonString);
      return UserModel.fromJson(decoded);
    } catch (_) {
      // Data korup — bersihkan agar tidak loop error
      clearSession();
      return null;
    }
  }

  /// Apakah ada sesi aktif yang tersimpan?
  bool get isLoggedIn => _p.getBool(_keyIsLoggedIn) ?? false;

  // ── Session: Last Route ────────────────────────────────────────────────────────

  /// Simpan route terakhir yang dikunjungi user (untuk deep link restore).
  Future<void> saveLastRoute(String path) async {
    await _p.setString(_keyLastRoute, path);
  }

  /// Baca route terakhir. Kembalikan `/wiki` jika belum ada.
  String getLastRoute() {
    return _p.getString(_keyLastRoute) ?? '/wiki';
  }

  // ── Logout ────────────────────────────────────────────────────────────────────

  /// Hapus semua data sesi (logout).
  Future<void> clearSession() async {
    await Future.wait([
      _p.remove(_keyUser),
      _p.remove(_keyIsLoggedIn),
      // Sengaja TIDAK hapus _keyLastRoute agar UX redirect lebih baik
    ]);
  }

  /// Hapus SEMUA data storage (untuk debugging / reset total).
  Future<void> clearAll() async {
    await _p.clear();
  }
}
