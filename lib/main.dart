import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';

// Providers — akan dibuat di langkah berikutnya
// import 'providers/auth_provider.dart';
// import 'providers/article_provider.dart';
// import 'providers/search_provider.dart';

// Router — akan dibuat di langkah berikutnya
// import 'router/app_router.dart';

void main() async {
  // Pastikan binding Flutter siap sebelum operasi async (SharedPreferences, dll).
  WidgetsFlutterBinding.ensureInitialized();

  // TODO: Inisialisasi SharedPreferences / Hive di sini jika diperlukan
  // final prefs = await SharedPreferences.getInstance();

  runApp(const KyWikiApp());
}

class KyWikiApp extends StatelessWidget {
  const KyWikiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // ── Providers didaftarkan di sini ──────────────────────────
        // Urutan penting: provider yang di-depend provider lain harus lebih atas.

        // ChangeNotifierProvider(create: (_) => AuthProvider()),
        //
        // ChangeNotifierProxyProvider<AuthProvider, ArticleProvider>(
        //   create: (_) => ArticleProvider(),
        //   update: (_, auth, article) => article!..updateAuth(auth),
        // ),
        //
        // ChangeNotifierProvider(create: (_) => SearchProvider()),
      ],
      // ── Placeholder: pakai MaterialApp biasa dulu sebelum GoRouter siap ──
      // Ganti dengan MaterialApp.router(...) setelah app_router.dart dibuat.
      child: MaterialApp(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const _PlaceholderHome(),
      ),

      // ── Uncomment ini setelah router/app_router.dart selesai ──────
      // child: MaterialApp.router(
      //   title: AppStrings.appName,
      //   debugShowCheckedModeBanner: false,
      //   theme: AppTheme.lightTheme,
      //   routerConfig: AppRouter.router,
      // ),
    );
  }
}

/// Placeholder sementara — akan diganti dengan GoRouter setelah router dibuat.
/// Menampilkan konfirmasi bahwa setup awal berhasil.
class _PlaceholderHome extends StatelessWidget {
  const _PlaceholderHome();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo placeholder
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                color: Colors.white,
                size: 44,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              AppStrings.appName,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.primary,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              AppStrings.appTagline,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 40),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFDCFCE7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF16A34A),
                    size: 18,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Setup fondasi berhasil! 🎉',
                    style: TextStyle(
                      color: Color(0xFF15803D),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Lanjut buat: theme → models → providers → router',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
