import '../models/article_model.dart';
import '../services/mock_service.dart';

/// Repository abstraksi untuk operasi artikel.
///
/// Keuntungan pola Repository:
/// - Provider tidak tahu apakah data dari mock, REST API, atau cache.
/// - Ganti backend (mock → Odoo) cukup di sini, provider tidak perlu diubah.
/// - Mudah di-mock saat unit testing.
///
/// Saat ini semua delegasi ke [MockService].
/// Saat backend Odoo siap → ganti ke [ApiService] tanpa menyentuh provider.
class ArticleRepository {
  ArticleRepository._();
  static final ArticleRepository instance = ArticleRepository._();

  final MockService _mock = MockService.instance;

  // ── Read ──────────────────────────────────────────────────────────────────

  /// Ambil semua artikel.
  Future<List<ArticleModel>> getAll() => _mock.fetchArticles();

  /// Ambil artikel berdasarkan [id].
  /// Lempar [ArticleNotFoundException] jika tidak ada.
  Future<ArticleModel> getById(String id) => _mock.fetchArticleById(id);

  /// Ambil artikel berdasarkan [category].
  Future<List<ArticleModel>> getByCategory(String category) =>
      _mock.fetchArticlesByCategory(category);

  /// Cari artikel berdasarkan [query].
  Future<List<ArticleModel>> search(String query) =>
      _mock.searchArticles(query);

  // ── Write (mock in-memory) ─────────────────────────────────────────────────
  // Saat koneksi ke Odoo: implementasi di sini ganti jadi ApiService.post / .put / .delete

  /// Tambah artikel baru.
  Future<void> create(ArticleModel article) async {
    // TODO: ganti dengan ApiService.post('/api/v1/wiki/articles', article.toJson())
    await Future.delayed(const Duration(milliseconds: 500));
  }

  /// Update artikel yang sudah ada.
  Future<void> update(ArticleModel article) async {
    // TODO: ganti dengan ApiService.put('/api/v1/wiki/articles/${article.id}', article.toJson())
    await Future.delayed(const Duration(milliseconds: 500));
  }

  /// Hapus artikel berdasarkan [id].
  Future<void> delete(String id) async {
    // TODO: ganti dengan ApiService.delete('/api/v1/wiki/articles/$id')
    await Future.delayed(const Duration(milliseconds: 400));
  }
}
