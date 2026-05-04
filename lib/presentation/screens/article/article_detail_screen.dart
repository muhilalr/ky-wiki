import 'package:flutter/material.dart';

/// Placeholder ArticleDetailScreen.
///
/// [articleId] null  → tampilkan daftar artikel untuk [category]
/// [articleId] ada   → tampilkan konten artikel
class ArticleDetailScreen extends StatelessWidget {
  final String? articleId;
  final String category;

  const ArticleDetailScreen({
    super.key,
    required this.articleId,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    if (articleId == null) {
      return Scaffold(
        body: Center(
          child: Text(
            '📄 Article List\nKategori: $category\n(placeholder)',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return Scaffold(
      body: Center(
        child: Text(
          '📖 Article Detail\nID: $articleId\nKategori: $category\n(placeholder)',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
