import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../providers/article_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../router/app_router.dart';
import '../../widgets/common/category_chip_widget.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/article/markdown_viewer.dart';

/// Screen detail satu artikel — render konten Markdown.
///
/// Dipakai di route `/wiki/:category/:articleId`.
/// Untuk daftar artikel per kategori → lihat [ArticleListScreen].
class ArticleDetailScreen extends StatefulWidget {
  final String articleId;
  final String category;

  const ArticleDetailScreen({
    super.key,
    required this.articleId,
    required this.category,
  });

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ArticleProvider>().loadArticleDetail(widget.articleId);
    });
  }

  @override
  void didUpdateWidget(ArticleDetailScreen old) {
    super.didUpdateWidget(old);
    if (old.articleId != widget.articleId) {
      context.read<ArticleProvider>().loadArticleDetail(widget.articleId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ArticleProvider>();
    final auth = context.watch<AuthProvider>();

    // Loading
    if (provider.isLoadingDetail) {
      return LoadingWidget.articleDetail();
    }

    // Error
    if (provider.hasDetailError) {
      return KyErrorWidget.fullPage(
        message: provider.detailError ?? AppStrings.articleLoadError,
        onRetry: () => provider.loadArticleDetail(widget.articleId),
      );
    }

    final article = provider.selectedArticle;
    if (article == null) return const SizedBox.shrink();

    return CustomScrollView(
      slivers: [
        // ── Article header ──────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(40, 36, 40, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Kategori chip
                CategoryChipWidget(category: article.category),
                const SizedBox(height: 16),

                // Judul
                Text(
                  article.title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                    height: 1.25,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 20),

                // Meta: author + tanggal + baca + tombol edit
                Row(
                  children: [
                    // Avatar author
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Center(
                        child: Text(
                          article.author.isNotEmpty
                              ? article.author[0].toUpperCase()
                              : '?',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          article.author,
                          style: GoogleFonts.dmSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          '${DateFormatter.long(article.lastUpdated)} · ${article.readingTimeMinutes} menit baca',
                          style: GoogleFonts.dmSans(
                            fontSize: 11,
                            color: AppColors.textDisabled,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),

                    // Tombol edit — hanya editor
                    if (auth.canEdit)
                      OutlinedButton.icon(
                        onPressed: () => context.goToEditorEdit(article.id),
                        icon: const Icon(Icons.edit_outlined, size: 15),
                        label: const Text(AppStrings.editorEdit),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          textStyle: GoogleFonts.dmSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                  ],
                ),

                // Tags
                if (article.tags.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: article.tags.map<Widget>((tag) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          '#$tag',
                          style: GoogleFonts.dmSans(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: Divider(height: 1)),

        // ── Markdown content ────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(40, 32, 40, 80),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 780),
              child: MarkdownViewer(data: article.content, selectable: true),
            ),
          ),
        ),
      ],
    );
  }
}
