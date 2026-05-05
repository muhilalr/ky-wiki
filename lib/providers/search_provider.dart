import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/models/article_model.dart';
import '../data/services/mock_service.dart';

/// Enum status pencarian.
enum SearchStatus { idle, loading, success, empty, error }

/// Provider untuk state live search artikel.
class SearchProvider extends ChangeNotifier {
  final MockService _mockService = MockService.instance;

  SearchStatus _status = SearchStatus.idle;
  String _query = '';
  List<ArticleModel> _results = [];
  String? _error;
  Timer? _debounceTimer;

  static const _debounceDuration = Duration(milliseconds: 400);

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

  void onQueryChanged(String newQuery) {
    _query = newQuery.trim();
    _debounceTimer?.cancel();

    if (_query.isEmpty) {
      _reset();
      return;
    }

    _status = SearchStatus.loading;
    notifyListeners();

    _debounceTimer = Timer(_debounceDuration, _executeSearch);
  }

  void clearSearch() {
    _debounceTimer?.cancel();
    _query = '';
    _reset();
  }

  Future<void> _executeSearch() async {
    final queryAtStart = _query;
    if (queryAtStart.isEmpty) {
      _reset();
      return;
    }

    try {
      final results = await _mockService.searchArticles(queryAtStart);
      if (_query != queryAtStart) return;

      _error = null;
      if (results.isEmpty) {
        _results = [];
        _status = SearchStatus.empty;
      } else {
        _results = results;
        _status = SearchStatus.success;
      }
    } catch (_) {
      if (_query != queryAtStart) return;

      _results = [];
      _error = 'Pencarian gagal. Coba lagi.';
      _status = SearchStatus.error;
    }

    notifyListeners();
  }

  void _reset() {
    _status = SearchStatus.idle;
    _results = [];
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }

  @override
  String toString() =>
      'SearchProvider(query: "$_query", status: $_status, results: ${_results.length})';
}
