import 'package:dio/dio.dart';

/// HTTP client terpusat menggunakan [Dio].
///
/// Saat ini BELUM digunakan — semua data masih dari [MockService].
/// File ini disiapkan agar koneksi ke backend Odoo bisa dilakukan
/// dengan hanya mengganti implementasi di repository, tanpa mengubah
/// provider atau UI.
///
/// Cara pakai saat backend siap:
/// 1. Set [baseUrl] ke URL Odoo / server KodingYuk.
/// 2. Ganti panggilan MockService di repository dengan method di sini.
/// 3. Tambahkan token ke header via interceptor.

class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  // ── Konfigurasi ──────────────────────────────────────────────────────────

  /// Base URL backend — ganti sesuai environment.
  static const String baseUrl = 'https://api.kodingyuk.id';

  /// Timeout koneksi dan response.
  static const _connectTimeout = Duration(seconds: 15);
  static const _receiveTimeout = Duration(seconds: 30);

  late final Dio _dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: _connectTimeout,
      receiveTimeout: _receiveTimeout,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  )..interceptors.addAll([_AuthInterceptor(), _LogInterceptor()]);

  // ── Public methods ────────────────────────────────────────────────────────

  /// GET request.
  Future<Response> get(String path, {Map<String, dynamic>? params}) =>
      _dio.get(path, queryParameters: params);

  /// POST request.
  Future<Response> post(String path, {dynamic data}) =>
      _dio.post(path, data: data);

  /// PUT request.
  Future<Response> put(String path, {dynamic data}) =>
      _dio.put(path, data: data);

  /// DELETE request.
  Future<Response> delete(String path) => _dio.delete(path);

  // ── Token management ──────────────────────────────────────────────────────

  /// Set Authorization header setelah login berhasil.
  void setToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  /// Hapus token saat logout.
  void clearToken() {
    _dio.options.headers.remove('Authorization');
  }
}

// ── Interceptors ──────────────────────────────────────────────────────────────

/// Interceptor untuk inject token ke setiap request.
class _AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Token sudah di-set via ApiService.setToken() — tidak perlu inject ulang di sini.
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      // Token expired — bisa trigger logout dari sini
      // AuthProvider.instance.logout();
    }
    handler.next(err);
  }
}

/// Interceptor logging untuk development.
class _LogInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // ignore: avoid_print
    print('[API] ${options.method} ${options.uri}');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    // ignore: avoid_print
    print('[API] ${response.statusCode} ${response.requestOptions.uri}');
    handler.next(response);
  }
}

// ── Custom Exception ──────────────────────────────────────────────────────────

class ApiException implements Exception {
  final int? statusCode;
  final String message;

  const ApiException({this.statusCode, required this.message});

  @override
  String toString() => 'ApiException($statusCode): $message';
}
