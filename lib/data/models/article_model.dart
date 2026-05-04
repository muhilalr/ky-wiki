import 'package:equatable/equatable.dart';

/// Model satu artikel wiki dari API.
///
/// Contoh JSON endpoint GET /api/v1/wiki/articles:
/// ```json
/// {
///   "id": "doc-101",
///   "title": "Panduan Kurikulum: Pengenalan KodyBlocksJR",
///   "category": "Kurikulum & Tools",
///   "author": "Sylvia Syamira Putri",
///   "content": "# KodyBlocksJR Dasar\n\n...",
///   "tags": ["kurikulum", "kodyblocksjr"],
///   "last_updated": "2026-04-20T10:00:00Z"
/// }
/// ```

class ArticleModel extends Equatable {
  final String id;
  final String title;

  /// Nama kategori — harus cocok dengan AppStrings.catXxx untuk mapping sidebar.
  final String category;

  final String author;

  /// Konten artikel dalam format Markdown murni — dirender oleh flutter_markdown.
  final String content;

  /// Daftar tag untuk filter dan chip tampilan.
  final List<String> tags;

  /// Waktu pembaruan terakhir dari server (UTC).
  final DateTime lastUpdated;

  const ArticleModel({
    required this.id,
    required this.title,
    required this.category,
    required this.author,
    required this.content,
    required this.tags,
    required this.lastUpdated,
  });

  // ── Computed helpers ────────────────────────────────────────────────────────

  /// Cuplikan teks awal konten (tanpa Markdown syntax) untuk preview card.
  /// Mengambil maksimal [maxLength] karakter pertama dari baris non-heading.
  String excerpt({int maxLength = 120}) {
    // Hapus syntax Markdown sederhana untuk preview bersih
    final cleaned = content
        .replaceAll(RegExp(r'#{1,6}\s'), '') // hapus heading #
        .replaceAll(RegExp(r'\*{1,2}'), '') // hapus bold/italic *
        .replaceAll(RegExp(r'`{1,3}'), '') // hapus code backtick
        .replaceAll(RegExp(r'\[([^\]]+)\]\([^)]+\)'), r'$1') // link → teks
        .replaceAll(RegExp(r'\n{2,}'), ' ') // newline ganda → spasi
        .replaceAll('\n', ' ')
        .trim();

    if (cleaned.length <= maxLength) return cleaned;
    return '${cleaned.substring(0, maxLength)}…';
  }

  /// Estimasi waktu baca dalam menit (asumsi 200 kata/menit).
  int get readingTimeMinutes {
    final wordCount = content.split(RegExp(r'\s+')).length;
    final minutes = (wordCount / 200).ceil();
    return minutes < 1 ? 1 : minutes;
  }

  // ── Serialization ───────────────────────────────────────────────────────────

  factory ArticleModel.fromJson(Map<String, dynamic> json) {
    return ArticleModel(
      id: json['id'] as String,
      title: json['title'] as String,
      category: json['category'] as String,
      author: json['author'] as String,
      content: json['content'] as String,
      tags: List<String>.from(json['tags'] as List),
      lastUpdated: DateTime.parse(json['last_updated'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'category': category,
    'author': author,
    'content': content,
    'tags': tags,
    'last_updated': lastUpdated.toIso8601String(),
  };

  // ── Utility ─────────────────────────────────────────────────────────────────

  ArticleModel copyWith({
    String? id,
    String? title,
    String? category,
    String? author,
    String? content,
    List<String>? tags,
    DateTime? lastUpdated,
  }) {
    return ArticleModel(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      author: author ?? this.author,
      content: content ?? this.content,
      tags: tags ?? this.tags,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    category,
    author,
    content,
    tags,
    lastUpdated,
  ];

  @override
  String toString() =>
      'ArticleModel(id: $id, title: $title, category: $category)';
}
