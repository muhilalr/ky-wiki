import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../providers/article_provider.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/sidebar/sidebar_widget.dart';

/// Shell utama wiki: sidebar permanen + area konten.
///
/// [child] adalah konten dari ShellRoute (list/detail artikel).
class HomeScreen extends StatefulWidget {
  final Widget child;
  const HomeScreen({super.key, required this.child});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ArticleProvider>().loadArticles();
    });
  }

  @override
  Widget build(BuildContext context) {
    final articleProvider = context.watch<ArticleProvider>();
    final currentPath = GoRouterState.of(context).uri.toString();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        children: [
          if (articleProvider.isLoadingList && articleProvider.allArticles.isEmpty)
            SizedBox(
              width: 264,
              child: ColoredBox(
                color: AppColors.surface,
                child: LoadingWidget.sidebar(),
              ),
            )
          else
            SidebarWidget(currentPath: currentPath),
          const VerticalDivider(width: 1),
          Expanded(
            child: ColoredBox(
              color: AppColors.background,
              child: widget.child,
            ),
          ),
        ],
      ),
    );
  }
}
