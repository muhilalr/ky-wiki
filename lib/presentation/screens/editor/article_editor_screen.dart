import 'package:flutter/material.dart';

/// Placeholder ArticleEditorScreen.
///
/// [articleId] null → mode tambah artikel baru
/// [articleId] ada  → mode edit artikel
class ArticleEditorScreen extends StatelessWidget {
  final String? articleId;
  const ArticleEditorScreen({super.key, required this.articleId});

  @override
  Widget build(BuildContext context) {
    final isNew = articleId == null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isNew ? '✏️ Tambah Artikel Baru' : '✏️ Edit Artikel'),
      ),
      body: Center(
        child: Text(
          isNew
              ? 'Editor: mode tambah baru\n(placeholder)'
              : 'Editor: edit artikel $articleId\n(placeholder)',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
