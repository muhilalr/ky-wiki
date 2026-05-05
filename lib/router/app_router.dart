import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_routes.dart';
import '../presentation/screens/article/article_detail_screen.dart';
import '../presentation/screens/article/article_list_screen.dart';
import '../presentation/screens/auth/login_screen.dart';
import '../presentation/screens/editor/article_editor_screen.dart';
import '../presentation/screens/home/home_screen.dart';
import '../presentation/screens/not_found_screen.dart';
import '../providers/auth_provider.dart';

abstract final class AppRouter {
  static final navigatorKey = GlobalKey<NavigatorState>();

  static GoRouter createRouter(AuthProvider authProvider) {
    return GoRouter(
      navigatorKey: navigatorKey,
      debugLogDiagnostics: true,
      initialLocation: AppRoutes.homePath,
      errorBuilder: (_, __) => const NotFoundScreen(),
      redirect: (BuildContext context, GoRouterState state) {
        final isLoggedIn = authProvider.isAuthenticated;
        final isOnLogin = state.matchedLocation == AppRoutes.loginPath;
        final isEditorRoute = state.matchedLocation.startsWith('/wiki/editor');

        if (!isLoggedIn && !isOnLogin) return AppRoutes.loginPath;
        if (isLoggedIn && isOnLogin) return AppRoutes.homePath;
        if (isEditorRoute && !authProvider.canEdit) return AppRoutes.homePath;
        return null;
      },
      refreshListenable: authProvider,
      routes: [
        GoRoute(
          name: AppRoutes.loginName,
          path: AppRoutes.loginPath,
          builder: (_, __) => const LoginScreen(),
        ),

        // Route editor harus didefinisikan sebelum route artikel generik
        // agar `/wiki/editor/new` tidak dianggap sebagai `/:category/:articleId`.
        GoRoute(
          name: AppRoutes.editorNewName,
          path: AppRoutes.editorNewPath,
          builder: (_, __) => const ArticleEditorScreen(articleId: null),
        ),
        GoRoute(
          name: AppRoutes.editorEditName,
          path: AppRoutes.editorEditPath,
          builder: (context, state) {
            final id = state.pathParameters[AppRoutes.paramArticleId];
            return ArticleEditorScreen(articleId: id);
          },
        ),

        ShellRoute(
          builder: (context, state, child) => HomeScreen(child: child),
          routes: [
            GoRoute(
              name: AppRoutes.homeName,
              path: AppRoutes.homePath,
              builder: (context, state) {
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
                return const _RedirectLoader();
              },
            ),
            GoRoute(
              name: AppRoutes.articleListName,
              path: AppRoutes.articleListPath,
              builder: (context, state) {
                final slug = state.pathParameters[AppRoutes.paramCategory] ?? '';
                final category = AppRoutes.slugToCategory[slug] ?? slug;
                return ArticleListScreen(category: category);
              },
              routes: [
                GoRoute(
                  name: AppRoutes.articleDetailName,
                  path: ':${AppRoutes.paramArticleId}',
                  builder: (context, state) {
                    final slug =
                        state.pathParameters[AppRoutes.paramCategory] ?? '';
                    final articleId =
                        state.pathParameters[AppRoutes.paramArticleId] ?? '';
                    final category = AppRoutes.slugToCategory[slug] ?? slug;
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

        GoRoute(
          name: AppRoutes.notFoundName,
          path: AppRoutes.notFoundPath,
          builder: (_, __) => const NotFoundScreen(),
        ),
      ],
    );
  }
}

class _RedirectLoader extends StatelessWidget {
  const _RedirectLoader();

  @override
  Widget build(BuildContext context) => const Scaffold(
    backgroundColor: Color(0xFFF5F7FA),
    body: Center(child: CircularProgressIndicator.adaptive()),
  );
}

extension AppNavigation on BuildContext {
  void goToCategory(String categoryName) {
    final slug = AppRoutes.categoryToSlug[categoryName];
    if (slug == null) return;
    goNamed(
      AppRoutes.articleListName,
      pathParameters: {AppRoutes.paramCategory: slug},
    );
  }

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

  void goToEditorNew() => goNamed(AppRoutes.editorNewName);

  void goToEditorEdit(String id) => goNamed(
    AppRoutes.editorEditName,
    pathParameters: {AppRoutes.paramArticleId: id},
  );

  void goToWiki() => goNamed(AppRoutes.homeName);

  void goToLogin() => goNamed(AppRoutes.loginName);
}
