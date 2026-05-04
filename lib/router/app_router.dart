import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_routes.dart';
import '../providers/auth_provider.dart';

// ── Screen imports ─────────────────────────────────────────────────────────────
// Placeholder screens — akan diganti dengan screen asli satu per satu
import '../presentation/screens/auth/login_screen.dart';
import '../presentation/screens/home/home_screen.dart';
import '../presentation/screens/article/article_detail_screen.dart';
import '../presentation/screens/editor/article_editor_screen.dart';
import '../presentation/screens/not_found_screen.dart';

/// Konfigurasi routing seluruh aplikasi KY-Wiki menggunakan GoRouter.
///
/// Arsitektur routing:
/// ```
/// /login                          → LoginScreen
/// /wiki                           → HomeScreen (shell: sidebar + konten)
///   /wiki/:category               → ArticleListScreen (di dalam HomeScreen)
///   /wiki/:category/:articleId    → ArticleDetailScreen (di dalam HomeScreen)
/// /wiki/editor/new                → ArticleEditorScreen (fullscreen, role: editor)
/// /wiki/editor/:articleId         → ArticleEditorScreen (fullscreen, role: editor)
/// /404                            → NotFoundScreen
/// *                               → redirect ke /404
/// ```
///
/// Redirect logic:
/// - Belum login  → redirect ke /login (kecuali sudah di /login)
/// - Sudah login  → redirect dari /login ke /wiki
/// - Bukan editor → redirect dari /wiki/editor/** ke /wiki

abstract final class AppRouter {
  /// Instance GoRouter — dipakai di [MaterialApp.router].
  ///
  /// [navigatorKey] disimpan static agar bisa diakses dari luar widget tree
  /// jika dibutuhkan (misal: snackbar dari provider).
  static final navigatorKey = GlobalKey<NavigatorState>();

  static GoRouter createRouter(AuthProvider authProvider) {
    return GoRouter(
      navigatorKey: navigatorKey,
      debugLogDiagnostics: true, // log route changes di console (dev only)
      initialLocation: AppRoutes.homePath,
      errorBuilder: (context, state) => const NotFoundScreen(),

      // ── Redirect Logic ────────────────────────────────────────────────────
      // Dipanggil setiap kali navigasi terjadi.
      // Kembalikan String path untuk redirect, atau null untuk lanjut normal.
      redirect: (BuildContext context, GoRouterState state) {
        final isLoggedIn = authProvider.isAuthenticated;
        final isOnLoginPage = state.matchedLocation == AppRoutes.loginPath;
        final isEditorRoute = state.matchedLocation.startsWith('/wiki/editor');

        // 1. Belum login & bukan di halaman login → paksa ke login
        if (!isLoggedIn && !isOnLoginPage) {
          return AppRoutes.loginPath;
        }

        // 2. Sudah login & masih di halaman login → langsung ke wiki
        if (isLoggedIn && isOnLoginPage) {
          return AppRoutes.homePath;
        }

        // 3. Bukan editor tapi coba akses route editor → tolak ke home
        if (isEditorRoute && !authProvider.canEdit) {
          return AppRoutes.homePath;
        }

        // Tidak perlu redirect
        return null;
      },

      // Dengarkan perubahan AuthProvider → trigger redirect otomatis
      refreshListenable: authProvider,

      // ── Route Definitions ─────────────────────────────────────────────────
      routes: [
        // ── /login ──────────────────────────────────────────────────────────
        GoRoute(
          name: AppRoutes.loginName,
          path: AppRoutes.loginPath,
          builder: (context, state) => const LoginScreen(),
        ),

        // ── /wiki (Shell Route — sidebar + konten utama) ─────────────────────
        // ShellRoute membungkus semua route wiki dalam satu scaffold bersama.
        // Sidebar & AppBar hanya dirender sekali, konten berganti di dalam shell.
        ShellRoute(
          builder: (context, state, child) {
            return HomeScreen(child: child);
          },
          routes: [
            // /wiki — beranda, redirect ke kategori pertama
            GoRoute(
              name: AppRoutes.homeName,
              path: AppRoutes.homePath,
              builder: (context, state) {
                // Redirect ke kategori pertama secara default
                // Dilakukan di sini (bukan di redirect global) agar
                // HomeScreen tetap bisa render shell sebelum navigasi
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (context.mounted) {
                    context.goNamed(
                      AppRoutes.articleListName,
                      pathParameters: {
                        AppRoutes.paramCategory: AppRoutes.slugKurikulum,
                      },
                    );
                  }
                });
                // Tampilkan loading singkat selama redirect
                return const _WikiRedirectLoader();
              },
            ),

            // /wiki/:category — daftar artikel per kategori
            GoRoute(
              name: AppRoutes.articleListName,
              path: AppRoutes.articleListPath,
              builder: (context, state) {
                final slug =
                    state.pathParameters[AppRoutes.paramCategory] ?? '';
                final category = AppRoutes.slugToCategory[slug] ?? '';
                return ArticleDetailScreen(
                  // Kirim null articleId → tampilkan list view untuk kategori ini
                  // HomeScreen.child akan handle pembedaan list vs detail
                  articleId: null,
                  category: category,
                );
              },

              // /wiki/:category/:articleId — detail artikel
              routes: [
                GoRoute(
                  name: AppRoutes.articleDetailName,
                  path: ':${AppRoutes.paramArticleId}',
                  builder: (context, state) {
                    final slug =
                        state.pathParameters[AppRoutes.paramCategory] ?? '';
                    final articleId =
                        state.pathParameters[AppRoutes.paramArticleId] ?? '';
                    final category = AppRoutes.slugToCategory[slug] ?? '';
                    return ArticleDetailScreen(
                      articleId: articleId,
                      category: category,
                    );
                  },
                ),
              ],
            ),
          ],
        ),

        // ── /wiki/editor — di LUAR ShellRoute (fullscreen, tanpa sidebar) ────

        // /wiki/editor/new — tambah artikel baru
        GoRoute(
          name: AppRoutes.editorNewName,
          path: AppRoutes.editorNewPath,
          builder: (context, state) => const ArticleEditorScreen(
            articleId: null, // null = mode tambah baru
          ),
        ),

        // /wiki/editor/:articleId — edit artikel
        GoRoute(
          name: AppRoutes.editorEditName,
          path: AppRoutes.editorEditPath,
          builder: (context, state) {
            final articleId = state.pathParameters[AppRoutes.paramArticleId];
            return ArticleEditorScreen(articleId: articleId);
          },
        ),

        // ── /404 ─────────────────────────────────────────────────────────────
        GoRoute(
          name: AppRoutes.notFoundName,
          path: AppRoutes.notFoundPath,
          builder: (context, state) => const NotFoundScreen(),
        ),
      ],
    );
  }
}

// ── Loader singkat saat redirect /wiki → /wiki/:category ──────────────────────

class _WikiRedirectLoader extends StatelessWidget {
  const _WikiRedirectLoader();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFFF5F7FA),
      body: Center(child: CircularProgressIndicator.adaptive()),
    );
  }
}

// ── Extension navigasi convenience untuk GoRouter ─────────────────────────────
// Dipakai di widget: context.goToArticle(category: '...', articleId: '...')

extension AppNavigation on BuildContext {
  // Navigasi ke daftar artikel kategori
  void goToCategory(String categoryName) {
    final slug = AppRoutes.categoryToSlug[categoryName];
    if (slug == null) return;
    goNamed(
      AppRoutes.articleListName,
      pathParameters: {AppRoutes.paramCategory: slug},
    );
  }

  // Navigasi ke detail artikel
  void goToArticle({required String categoryName, required String articleId}) {
    final slug = AppRoutes.categoryToSlug[categoryName];
    if (slug == null) return;
    goNamed(
      AppRoutes.articleDetailName,
      pathParameters: {
        AppRoutes.paramCategory: slug,
        AppRoutes.paramArticleId: articleId,
      },
    );
  }

  // Navigasi ke editor (tambah baru)
  void goToEditorNew() => goNamed(AppRoutes.editorNewName);

  // Navigasi ke editor (edit artikel)
  void goToEditorEdit(String articleId) => goNamed(
    AppRoutes.editorEditName,
    pathParameters: {AppRoutes.paramArticleId: articleId},
  );

  // Kembali ke home wiki
  void goToWiki() => goNamed(AppRoutes.homeName);

  // Kembali ke login (force logout navigation)
  void goToLogin() => goNamed(AppRoutes.loginName);
}
