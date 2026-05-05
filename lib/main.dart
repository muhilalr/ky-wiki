import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'data/services/local_storage_service.dart';
import 'providers/auth_provider.dart';
import 'providers/article_provider.dart';
import 'providers/search_provider.dart';
import 'router/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalStorageService.instance.init();
  await initializeDateFormatting('id_ID', null);
  runApp(const KyWikiApp());
}

class KyWikiApp extends StatelessWidget {
  const KyWikiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // 1. Auth — paling atas, dibaca oleh GoRouter redirect
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        // 2. Article — list, detail, CRUD
        ChangeNotifierProvider(create: (_) => ArticleProvider()),
        // 3. Search — live search + debouncer
        ChangeNotifierProvider(create: (_) => SearchProvider()),
      ],
      // ── Pakai Builder agar context bisa akses AuthProvider sebelum
      //    GoRouter dibuat — penting untuk refreshListenable.
      child: Builder(
        builder: (context) {
          final authProvider = context.read<AuthProvider>();

          // Restore sesi saat app pertama dibuka
          // (fire-and-forget, GoRouter refreshListenable handle redirect)
          authProvider.tryRestoreSession();

          final router = AppRouter.createRouter(authProvider);

          return MaterialApp.router(
            title: AppStrings.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            routerConfig: router,
          );
        },
      ),
    );
  }
}
