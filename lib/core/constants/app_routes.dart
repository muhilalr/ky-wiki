/// Konstanta nama route dan path untuk GoRouter.
///
/// Pisah nama (name) dan path supaya:
/// - `name`  → dipakai di `context.goNamed(...)` — aman dari typo.
/// - `path`  → mendefinisikan URL aktual di browser.
///
/// Contoh URL yang dihasilkan:
///   /login
///   /wiki
///   /wiki/kurikulum-tools
///   /wiki/kurikulum-tools/doc-101
///   /wiki/editor/new
///   /wiki/editor/doc-101

abstract final class AppRoutes {
  // ── Auth ───────────────────────────────────────────────────────────────────
  /// Halaman login.
  static const String loginName = 'login';
  static const String loginPath = '/login';

  // ── Wiki Root ──────────────────────────────────────────────────────────────
  /// Beranda wiki — redirect ke kategori pertama jika belum pilih.
  static const String homeName = 'home';
  static const String homePath = '/wiki';

  // ── Article List (per kategori) ────────────────────────────────────────────
  /// Daftar artikel dalam satu kategori.
  ///
  /// Path param: `:category` → slug kategori, misal "kurikulum-tools".
  static const String articleListName = 'article-list';
  static const String articleListPath = '/wiki/:category';

  /// Nama param route untuk slug kategori.
  static const String paramCategory = 'category';

  // ── Article Detail ─────────────────────────────────────────────────────────
  /// Halaman baca artikel.
  ///
  /// Path params: `:category` + `:articleId`, misal "kurikulum-tools/doc-101".
  static const String articleDetailName = 'article-detail';
  static const String articleDetailPath = '/wiki/:category/:articleId';

  /// Nama param route untuk ID artikel.
  static const String paramArticleId = 'articleId';

  // ── Editor (role: editor only) ─────────────────────────────────────────────
  /// Form tambah artikel baru.
  static const String editorNewName = 'editor-new';
  static const String editorNewPath = '/wiki/editor/new';

  /// Form edit artikel yang sudah ada.
  ///
  /// Path param: `:articleId`.
  static const String editorEditName = 'editor-edit';
  static const String editorEditPath = '/wiki/editor/:articleId';

  // ── Fallback ───────────────────────────────────────────────────────────────
  /// Route 404 — halaman tidak ditemukan.
  static const String notFoundName = 'not-found';
  static const String notFoundPath = '/404';

  // ── Category Slugs ─────────────────────────────────────────────────────────
  /// Slug URL untuk tiap kategori artikel.
  /// Dipakai saat membangun path navigasi ke articleListPath.
  ///
  /// Contoh: `context.goNamed(AppRoutes.articleListName,
  ///           pathParameters: {AppRoutes.paramCategory: AppRoutes.slugKurikulum})`
  static const String slugKurikulum = 'kurikulum-tools';
  static const String slugSistem = 'sistem-internal';
  static const String slugSOP = 'sop-operasional';

  /// Map dari nama kategori (dari API) ke slug URL.
  static const Map<String, String> categoryToSlug = {
    'Kurikulum & Tools': slugKurikulum,
    'Sistem Internal': slugSistem,
    'SOP & Operasional': slugSOP,
  };

  /// Map kebalikan: slug URL → nama kategori (untuk filter artikel).
  static const Map<String, String> slugToCategory = {
    slugKurikulum: 'Kurikulum & Tools',
    slugSistem: 'Sistem Internal',
    slugSOP: 'SOP & Operasional',
  };
}
