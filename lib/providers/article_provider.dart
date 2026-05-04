import 'package:flutter/foundation.dart';

import '../data/models/article_model.dart';
import '../data/services/mock_service.dart';

/// Enum status loading artikel.
enum ArticleStatus { idle, loading, success, error }

/// Provider untuk semua state yang berkaitan dengan artikel wiki.
///
/// Tanggung jawab:
/// 1. Fetch semua artikel dari [MockService].
/// 2. Filter artikel berdasarkan kategori (untuk sidebar navigation).
/// 3. Ambil satu artikel untuk halaman detail.
/// 4. CRUD mock: tambah, edit, hapus artikel (in-memory, role editor only).
///
/// Cara pakai di widget:
/// ```dart
/// // Di initState / didChangeDependencies
/// context.read<ArticleProvider>().loadArticles();
///
/// // Di build
/// final provider = context.watch<ArticleProvider>();
/// final articles = provider.articlesByCategory('Kurikulum & Tools');
/// ```

class ArticleProvider extends ChangeNotifier {
  // ── Dependencies ─────────────────────────────────────────────────────────────
  final MockService _mockService = MockService.instance;

  // ── State: daftar artikel ─────────────────────────────────────────────────────
  ArticleStatus _listStatus = ArticleStatus.idle;
  List<ArticleModel> _allArticles = [];
  String? _listError;

  // ── State: artikel yang sedang dibuka (detail) ────────────────────────────────
  ArticleStatus _detailStatus = ArticleStatus.idle;
  ArticleModel? _selectedArticle;
  String? _detailError;

  // ── State: operasi CRUD ───────────────────────────────────────────────────────
  bool _isMutating = false; // loading saat save/delete
  String? _mutateError;
  String? _mutateSuccess;

  // ── Getters: list state ───────────────────────────────────────────────────────

  ArticleStatus get listStatus => _listStatus;
  List<ArticleModel> get allArticles => List.unmodifiable(_allArticles);
  String? get listError => _listError;

  bool get isLoadingList => _listStatus == ArticleStatus.loading;
  bool get hasListError => _listStatus == ArticleStatus.error;
  bool get isListLoaded => _listStatus == ArticleStatus.success;

  // ── Getters: detail state ─────────────────────────────────────────────────────

  ArticleStatus get detailStatus => _detailStatus;
  ArticleModel? get selectedArticle => _selectedArticle;
  String? get detailError => _detailError;

  bool get isLoadingDetail => _detailStatus == ArticleStatus.loading;
  bool get hasDetailError => _detailStatus == ArticleStatus.error;

  // ── Getters: CRUD state ───────────────────────────────────────────────────────

  bool get isMutating => _isMutating;
  String? get mutateError => _mutateError;
  String? get mutateSuccess => _mutateSuccess;

  // ── Computed: filter & statistik ─────────────────────────────────────────────

  /// Daftar artikel untuk kategori tertentu, diurutkan terbaru dulu.
  List<ArticleModel> articlesByCategory(String category) {
    return _allArticles.where((a) => a.category == category).toList()
      ..sort((a, b) => b.lastUpdated.compareTo(a.lastUpdated));
  }

  /// Total jumlah artikel per kategori — untuk badge counter di sidebar.
  Map<String, int> get countByCategory {
    final counts = <String, int>{};
    for (final article in _allArticles) {
      counts[article.category] = (counts[article.category] ?? 0) + 1;
    }
    return counts;
  }

  /// 5 artikel yang paling baru diupdate — untuk widget "Baru Diperbarui" di home.
  List<ArticleModel> get recentArticles {
    final sorted = [..._allArticles]
      ..sort((a, b) => b.lastUpdated.compareTo(a.lastUpdated));
    return sorted.take(5).toList();
  }

  /// Total artikel di semua kategori.
  int get totalArticles => _allArticles.length;

  // ── Load All Articles ─────────────────────────────────────────────────────────

  /// Muat semua artikel dari service.
  ///
  /// [forceRefresh] = true → load ulang meski data sudah ada (pull-to-refresh).
  Future<void> loadArticles({bool forceRefresh = false}) async {
    // Skip jika sudah loaded dan tidak force refresh
    if (_listStatus == ArticleStatus.success && !forceRefresh) return;

    _listError = null;
    _listStatus = ArticleStatus.loading;
    notifyListeners();

    try {
      final articles = await _mockService.fetchArticles();
      _allArticles = articles;
      _listStatus = ArticleStatus.success;
    } catch (e) {
      _listError = 'Gagal memuat artikel. Periksa koneksi kamu.';
      _listStatus = ArticleStatus.error;
    }

    notifyListeners();
  }

  // ── Load Article Detail ───────────────────────────────────────────────────────

  /// Ambil detail satu artikel berdasarkan [articleId].
  ///
  /// Jika artikel sudah ada di cache [_allArticles], pakai data lokal dulu
  /// tanpa memanggil service lagi (tetap cepat).
  Future<void> loadArticleDetail(String articleId) async {
    // Reset detail state sebelumnya
    _detailError = null;
    _selectedArticle = null;
    _detailStatus = ArticleStatus.loading;
    notifyListeners();

    try {
      // Coba dari cache dulu
      final cached = _allArticles.where((a) => a.id == articleId);
      if (cached.isNotEmpty) {
        _selectedArticle = cached.first;
        _detailStatus = ArticleStatus.success;
      } else {
        // Fallback ke service jika belum ada di cache
        _selectedArticle = await _mockService.fetchArticleById(articleId);
        _detailStatus = ArticleStatus.success;
      }
    } on ArticleNotFoundException {
      _detailError = 'Artikel tidak ditemukan.';
      _detailStatus = ArticleStatus.error;
    } catch (e) {
      _detailError = 'Gagal memuat artikel. Periksa koneksi kamu.';
      _detailStatus = ArticleStatus.error;
    }

    notifyListeners();
  }

  /// Bersihkan artikel yang sedang dibuka (saat keluar dari halaman detail).
  void clearSelectedArticle() {
    _selectedArticle = null;
    _detailStatus = ArticleStatus.idle;
    _detailError = null;
    notifyListeners();
  }

  // ── CRUD: Tambah Artikel ──────────────────────────────────────────────────────

  /// Tambah artikel baru (in-memory mock).
  ///
  /// Di production, ini akan memanggil POST /api/v1/wiki/articles.
  Future<bool> addArticle(ArticleModel article) async {
    _startMutating();

    try {
      // Simulasi delay API
      await Future.delayed(const Duration(milliseconds: 800));

      // Cek duplikat ID
      if (_allArticles.any((a) => a.id == article.id)) {
        throw Exception('ID artikel sudah ada.');
      }

      _allArticles.insert(0, article); // Tambah di posisi pertama (terbaru)
      _mutateSuccess = 'Artikel berhasil ditambahkan!';
      _stopMutating(success: true);
      return true;
    } catch (e) {
      _mutateError = 'Gagal menambahkan artikel: ${e.toString()}';
      _stopMutating(success: false);
      return false;
    }
  }

  // ── CRUD: Update Artikel ──────────────────────────────────────────────────────

  /// Update artikel yang sudah ada (in-memory mock).
  ///
  /// Di production, ini akan memanggil PUT /api/v1/wiki/articles/:id.
  Future<bool> updateArticle(ArticleModel updated) async {
    _startMutating();

    try {
      await Future.delayed(const Duration(milliseconds: 800));

      final index = _allArticles.indexWhere((a) => a.id == updated.id);
      if (index == -1) throw ArticleNotFoundException(updated.id);

      _allArticles[index] = updated;

      // Perbarui selectedArticle jika yang diedit adalah artikel yang sedang dibuka
      if (_selectedArticle?.id == updated.id) {
        _selectedArticle = updated;
      }

      _mutateSuccess = 'Artikel berhasil disimpan!';
      _stopMutating(success: true);
      return true;
    } on ArticleNotFoundException {
      _mutateError = 'Artikel tidak ditemukan.';
      _stopMutating(success: false);
      return false;
    } catch (e) {
      _mutateError = 'Gagal menyimpan artikel.';
      _stopMutating(success: false);
      return false;
    }
  }

  // ── CRUD: Hapus Artikel ───────────────────────────────────────────────────────

  /// Hapus artikel berdasarkan [articleId] (in-memory mock).
  ///
  /// Di production, ini akan memanggil DELETE /api/v1/wiki/articles/:id.
  Future<bool> deleteArticle(String articleId) async {
    _startMutating();

    try {
      await Future.delayed(const Duration(milliseconds: 600));

      final existed = _allArticles.any((a) => a.id == articleId);
      if (!existed) throw ArticleNotFoundException(articleId);

      _allArticles.removeWhere((a) => a.id == articleId);

      if (_selectedArticle?.id == articleId) {
        _selectedArticle = null;
        _detailStatus = ArticleStatus.idle;
      }

      _mutateSuccess = 'Artikel berhasil dihapus.';
      _stopMutating(success: true);
      return true;
    } on ArticleNotFoundException {
      _mutateError = 'Artikel tidak ditemukan.';
      _stopMutating(success: false);
      return false;
    } catch (e) {
      _mutateError = 'Gagal menghapus artikel.';
      _stopMutating(success: false);
      return false;
    }
  }

  // ── CRUD state helpers ────────────────────────────────────────────────────────

  void clearMutateState() {
    _mutateError = null;
    _mutateSuccess = null;
    notifyListeners();
  }

  void _startMutating() {
    _isMutating = true;
    _mutateError = null;
    _mutateSuccess = null;
    notifyListeners();
  }

  void _stopMutating({required bool success}) {
    _isMutating = false;
    notifyListeners();
  }

  @override
  String toString() =>
      'ArticleProvider(total: ${_allArticles.length}, status: $_listStatus)';
}
