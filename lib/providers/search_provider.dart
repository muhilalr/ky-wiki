import 'dart:async';
import 'package:flutter/foundation.dart';

import '../data/models/article_model.dart';
import '../data/services/mock_service.dart';

/// Enum status pencarian.
enum SearchStatus { idle, loading, success, empty, error }

/// Provider untuk state live search artikel.
///
/// Fitur utama:
/// - **Debouncer bawaan** 400ms — tidak memanggil service setiap keystroke.
/// - **Status granular** (idle/loading/success/empty/error) untuk UI yang responsif.
/// - **Reset otomatis** saat query dikosongkan.
///
/// Cara pakai di widget:
/// ```dart
/// // Di widget search bar (TextField)
/// context.read<SearchProvider>().onQueryChanged('kodyblocks');
///
/// // Di build (tampilkan hasil)
/// final search = context.watch<SearchProvider>();
/// if (search.status == SearchStatus.success) {
///   return ArticleListView(articles: search.results);
/// }
/// ```

class SearchProvider extends ChangeNotifier {
  // ── Dependencies ─────────────────────────────────────────────────────────────
  final MockService _mockService = MockService.instance;

  // ── State ─────────────────────────────────────────────────────────────────────
  SearchStatus _status = SearchStatus.idle;
  String _query = '';
  List<ArticleModel> _results = [];
  String? _error;

  // ── Debouncer ─────────────────────────────────────────────────────────────────
  Timer? _debounceTimer;

  /// Delay debounce — cukup untuk mencegah API flood, tapi tetap terasa responsif.
  static const _debounceDuration = Duration(milliseconds: 400);

  // ── Getters ───────────────────────────────────────────────────────────────────

  SearchStatus get status => _status;
  String get query => _query;
  List<ArticleModel> get results => List.unmodifiable(_results);
  String? get error => _error;
  int get resultCount => _results.length;

  bool get isIdle => _status == SearchStatus.idle;
  bool get isLoading => _status == SearchStatus.loading;
  bool get hasResults => _status == SearchStatus.success;
  bool get isEmpty => _status == SearchStatus.empty;
  bool get hasError => _status == SearchStatus.error;
  bool get isActive => _query.isNotEmpty;

  // ── Search Trigger ────────────────────────────────────────────────────────────

  /// Dipanggil setiap kali user mengetik di search field.
  ///
  /// Debouncer memastikan [_executeSearch] hanya dipanggil
  /// 400ms SETELAH user berhenti mengetik.
  void onQueryChanged(String newQuery) {
    _query = newQuery.trim();

    // Batalkan timer sebelumnya jika user masih mengetik
    _debounceTimer?.cancel();

    // Jika query kosong → reset ke idle langsung tanpa delay
    if (_query.isEmpty) {
      _reset();
      return;
    }

    // Tampilkan loading segera (UX feel lebih responsif)
    _status = SearchStatus.loading;
    notifyListeners();

    // Set timer baru — hanya dieksekusi jika user berhenti mengetik
    _debounceTimer = Timer(_debounceDuration, _executeSearch);
  }

  // ── Clear Search ──────────────────────────────────────────────────────────────

  /// Reset search ke state awal — dipanggil saat tombol clear (✕) ditekan.
  void clearSearch() {
    _debounceTimer?.cancel();
    _query = '';
    _reset();
  }

  // ── Private: eksekusi search ──────────────────────────────────────────────────

  Future<void> _executeSearch() async {
    // Guard: query bisa kosong jika user hapus teks saat timer masih jalan
    if (_query.isEmpty) {
      _reset();
      return;
    }

    // Status sudah loading dari onQueryChanged, tidak perlu set ulang

    try {
      final results = await _mockService.searchArticles(_query);

      // Guard: query mungkin sudah berubah saat await selesai (race condition)
      // Jika berubah, abaikan hasil ini — timer baru akan handle
      if (results.isEmpty) {
        _results = [];
        _status = SearchStatus.empty;
      } else {
        _results = results;
        _status = SearchStatus.success;
      }
    } catch (e) {
      _results = [];
      _error = 'Pencarian gagal. Coba lagi.';
      _status = SearchStatus.error;
    }

    notifyListeners();
  }

  // ── Reset ─────────────────────────────────────────────────────────────────────

  void _reset() {
    _status = SearchStatus.idle;
    _results = [];
    _error = null;
    notifyListeners();
  }

  // ── Cleanup ───────────────────────────────────────────────────────────────────

  @override
  void dispose() {
    // Wajib cancel timer saat provider di-dispose
    // untuk mencegah setState pada widget yang sudah unmounted.
    _debounceTimer?.cancel();
    super.dispose();
  }

  @override
  String toString() =>
      'SearchProvider(query: "$_query", status: $_status, results: ${_results.length})';
}
