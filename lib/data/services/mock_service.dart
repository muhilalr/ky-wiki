import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

import '../models/article_model.dart';
import '../models/user_model.dart';
import '../models/user_role.dart';

/// Service yang menyimulasikan respons API menggunakan data lokal (assets).
///
/// Dipakai selama development sebelum backend Odoo siap.
/// Saat backend sudah ada, tinggal ganti implementasi di [ArticleRepository]
/// dan [AuthRepository] — MockService tidak perlu disentuh lagi.
///
/// Semua method mengembalikan [Future] dengan delay kecil
/// untuk mensimulasikan latency jaringan nyata.

class MockService {
  MockService._();
  static final MockService instance = MockService._();

  // Simulasi network delay agar UI loading state terlihat saat dev
  static const _fakeDelay = Duration(milliseconds: 600);

  // ── Articles ────────────────────────────────────────────────────────────────

  /// Muat semua artikel dari assets/mock_data/articles.json.
  Future<List<ArticleModel>> fetchArticles() async {
    await Future.delayed(_fakeDelay);

    try {
      final jsonString = await rootBundle.loadString(
        'assets/mock_data/articles.json',
      );
      final Map<String, dynamic> decoded = jsonDecode(jsonString);

      if (decoded['status'] != 'success') {
        throw Exception('Mock API: status bukan success');
      }

      final List<dynamic> rawList = decoded['data'] as List;
      return rawList
          .map((e) => ArticleModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('MockService.fetchArticles gagal: $e');
    }
  }

  /// Ambil satu artikel berdasarkan [id].
  /// Lempar [ArticleNotFoundException] jika tidak ditemukan.
  Future<ArticleModel> fetchArticleById(String id) async {
    final all = await fetchArticles();
    try {
      return all.firstWhere((a) => a.id == id);
    } on StateError {
      throw ArticleNotFoundException(id);
    }
  }

  /// Ambil daftar artikel berdasarkan [category].
  Future<List<ArticleModel>> fetchArticlesByCategory(String category) async {
    final all = await fetchArticles();
    return all.where((a) => a.category == category).toList();
  }

  /// Cari artikel berdasarkan [query] (judul + tags, case-insensitive).
  Future<List<ArticleModel>> searchArticles(String query) async {
    if (query.trim().isEmpty) return fetchArticles();

    final all = await fetchArticles();
    final term = query.toLowerCase().trim();

    return all.where((a) {
      final inTitle = a.title.toLowerCase().contains(term);
      final inTags = a.tags.any((t) => t.toLowerCase().contains(term));
      final inAuthor = a.author.toLowerCase().contains(term);
      return inTitle || inTags || inAuthor;
    }).toList();
  }

  // ── Auth (Mock Login) ───────────────────────────────────────────────────────

  /// Simulasi login.
  ///
  /// Kredensial mock yang valid:
  /// | Email                     | Password | Role        |
  /// |---------------------------|----------|-------------|
  /// | sylvia@kodingyuk.id       | 123456   | management  |
  /// | aril@kodingyuk.id         | 123456   | headIntern  |
  /// | budi@kodingyuk.id         | 123456   | trainer     |
  /// | intern@kodingyuk.id       | 123456   | intern      |
  ///
  /// Kembalikan [UserModel] jika berhasil, lempar [InvalidCredentialsException]
  /// jika email/password salah.
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    await Future.delayed(_fakeDelay);

    final mockUsers = _buildMockUsers();
    final match = mockUsers.where(
      (u) => u.email.toLowerCase() == email.toLowerCase().trim(),
    );

    if (match.isEmpty) {
      throw InvalidCredentialsException('Email tidak ditemukan.');
    }

    // Semua mock user pakai password yang sama: 123456
    if (password != '123456') {
      throw InvalidCredentialsException('Password salah.');
    }

    return match.first;
  }

  // ── Mock data builders ──────────────────────────────────────────────────────

  List<UserModel> _buildMockUsers() => const [
    UserModel(
      id: 'usr-001',
      name: 'Sylvia Syamira Putri',
      email: 'sylvia@kodingyuk.id',
      role: UserRole.management,
    ),
    UserModel(
      id: 'usr-002',
      name: 'Aril',
      email: 'aril@kodingyuk.id',
      role: UserRole.headIntern,
    ),
    UserModel(
      id: 'usr-003',
      name: 'Budi Trainer',
      email: 'budi@kodingyuk.id',
      role: UserRole.trainer,
    ),
    UserModel(
      id: 'usr-004',
      name: 'Intern KodingYuk',
      email: 'intern@kodingyuk.id',
      role: UserRole.intern,
    ),
  ];
}

// ── Custom Exceptions ──────────────────────────────────────────────────────────

class ArticleNotFoundException implements Exception {
  final String articleId;
  const ArticleNotFoundException(this.articleId);

  @override
  String toString() =>
      'ArticleNotFoundException: artikel "$articleId" tidak ditemukan.';
}

class InvalidCredentialsException implements Exception {
  final String message;
  const InvalidCredentialsException(this.message);

  @override
  String toString() => 'InvalidCredentialsException: $message';
}
