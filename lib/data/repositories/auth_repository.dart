import '../models/user_model.dart';
import '../services/local_storage_service.dart';
import '../services/mock_service.dart';

/// Repository abstraksi untuk operasi autentikasi.
///
/// Keuntungan pola Repository:
/// - [AuthProvider] tidak tahu apakah login via mock, REST, atau OAuth.
/// - Ganti ke Odoo/backend nyata cukup di sini — provider tidak berubah.
///
/// Saat ini delegasi ke [MockService] + [LocalStorageService].
/// Saat backend Odoo siap → implementasi [login] ganti ke ApiService.
class AuthRepository {
  AuthRepository._();
  static final AuthRepository instance = AuthRepository._();

  final MockService _mock = MockService.instance;
  final LocalStorageService _storage = LocalStorageService.instance;

  // ── Login ─────────────────────────────────────────────────────────────────

  /// Login dengan [email] dan [password].
  ///
  /// Flow:
  /// 1. Validasi kredensial via [MockService.login]
  /// 2. Simpan sesi ke [LocalStorageService]
  /// 3. Kembalikan [UserModel]
  ///
  /// Lempar [InvalidCredentialsException] jika kredensial salah.
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    // TODO: ganti dengan ApiService.post('/api/v1/auth/login', {...})
    final user = await _mock.login(email: email, password: password);
    await _storage.saveUser(user);
    return user;
  }

  // ── Session ───────────────────────────────────────────────────────────────

  /// Baca sesi yang tersimpan. Null jika belum login / sesi expired.
  UserModel? getStoredSession() => _storage.getUser();

  /// Apakah ada sesi aktif?
  bool get hasSession => _storage.isLoggedIn;

  // ── Logout ────────────────────────────────────────────────────────────────

  /// Hapus sesi dari local storage.
  Future<void> logout() => _storage.clearSession();
}
