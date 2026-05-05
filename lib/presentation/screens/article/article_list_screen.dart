import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../data/models/article_model.dart';
import '../../../providers/article_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../router/app_router.dart';
import '../../widgets/common/category_chip_widget.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/role_guard_widget.dart';

/// Screen daftar artikel per kategori.
///
/// Menampilkan grid [ArticleModel] untuk satu [category] tertentu.
/// Dipakai oleh GoRouter di route `/wiki/:category`.
class ArticleListScreen extends StatelessWidget {
  final String category;
  const ArticleListScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ArticleProvider>();

    // Loading state
    if (provider.isLoadingList) {
      return LoadingWidget.articleList();
    }

    // Error state
    if (provider.hasListError) {
      return KyErrorWidget.fullPage(
        message: provider.listError ?? AppStrings.articleLoadError,
        onRetry: () => provider.loadArticles(forceRefresh: true),
      );
    }

    final articles = provider.articlesByCategory(category);

    return CustomScrollView(
      slivers: [
        // ── Header ───────────────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: _CategoryHeader(category: category, count: articles.length),
        ),
        const SliverToBoxAdapter(child: Divider(height: 1)),

        // ── Empty state ───────────────────────────────────────────────────────
        if (articles.isEmpty)
          SliverFillRemaining(
            child: KyErrorWidget.empty(
              icon: Icons.folder_open_rounded,
              title: AppStrings.articleEmpty,
              subtitle: 'Belum ada artikel di kategori ini.',
              action: RoleGuardWidget(
                editorOnly: true,
                child: ElevatedButton.icon(
                  onPressed: () => context.goToEditorNew(),
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: const Text(AppStrings.editorAddNew),
                ),
              ),
            ),
          )
        else
          // ── Grid artikel ──────────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.all(24),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 380,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1.3,
              ),
              delegate: SliverChildBuilderDelegate((context, i) {
                final a = articles[i];
                return _ArticleGridCard(
                  article: a,
                  onTap: () => context.goToArticle(
                    categoryName: category,
                    articleId: a.id,
                  ),
                  onEdit: () => context.goToEditorEdit(a.id),
                  onDelete: () => _confirmDelete(context, provider, a),
                );
              }, childCount: articles.length),
            ),
          ),
      ],
    );
  }

  // ── Delete dialog ───────────────────────────────────────────────────────────
  Future<void> _confirmDelete(
    BuildContext context,
    ArticleProvider provider,
    ArticleModel article,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          AppStrings.editorDeleteConfirmTitle,
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        content: Text(
          '"${article.title}"\n\n${AppStrings.editorDeleteConfirmBody}',
          style: GoogleFonts.dmSans(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(AppStrings.editorDeleteCancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              AppStrings.editorDeleteConfirm,
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final ok = await provider.deleteArticle(article.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ok
                  ? AppStrings.editorDeleteSuccess
                  : AppStrings.editorDeleteError,
            ),
            backgroundColor: ok ? AppColors.success : AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    }
  }
}

// ── Sub-widgets ────────────────────────────────────────────────────────────────

class _CategoryHeader extends StatelessWidget {
  final String category;
  final int count;
  const _CategoryHeader({required this.category, required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(32, 32, 32, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CategoryChipWidget(category: category),
          const SizedBox(height: 14),
          Text(
            category,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$count artikel tersedia',
            style: GoogleFonts.dmSans(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          // Tombol tambah — hanya editor
          RoleGuardWidget(
            editorOnly: true,
            child: Padding(
              padding: const EdgeInsets.only(top: 16),
              child: OutlinedButton.icon(
                onPressed: () => context.goToEditorNew(),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text(AppStrings.editorAddNew),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArticleGridCard extends StatefulWidget {
  final ArticleModel article;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ArticleGridCard({
    required this.article,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<_ArticleGridCard> createState() => _ArticleGridCardState();
}

class _ArticleGridCardState extends State<_ArticleGridCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final a = widget.article;
    final auth = context.watch<AuthProvider>();

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          transform: Matrix4.translationValues(0, _hovered ? -2 : 0, 0),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _hovered
                  ? AppColors.primary.withOpacity(0.4)
                  : AppColors.border,
              width: _hovered ? 1.5 : 1,
            ),
            boxShadow: _hovered ? AppColors.cardShadow : [],
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header: judul + menu ────────────────────────────────────
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      a.title,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: _hovered ? AppColors.primary : AppColors.ink,
                        height: 1.35,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // Menu edit/delete — hanya editor
                  if (auth.canEdit)
                    _CardMenu(onEdit: widget.onEdit, onDelete: widget.onDelete),
                ],
              ),
              const SizedBox(height: 8),

              // ── Excerpt ─────────────────────────────────────────────────
              Expanded(
                child: Text(
                  a.excerpt(maxLength: 100),
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    height: 1.55,
                  ),
                  overflow: TextOverflow.fade,
                ),
              ),
              const SizedBox(height: 12),

              // ── Footer: author + estimasi baca ──────────────────────────
              Row(
                children: [
                  // Avatar inisial
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        a.author.isNotEmpty ? a.author[0] : '?',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      a.author,
                      style: GoogleFonts.dmSans(
                        fontSize: 11,
                        color: AppColors.textDisabled,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(
                    Icons.schedule_rounded,
                    size: 11,
                    color: AppColors.textDisabled,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    '${a.readingTimeMinutes} mnt',
                    style: GoogleFonts.dmSans(
                      fontSize: 11,
                      color: AppColors.textDisabled,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardMenu extends StatelessWidget {
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  const _CardMenu({required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: Icon(
        Icons.more_vert_rounded,
        size: 16,
        color: AppColors.textDisabled,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'edit',
          child: Row(
            children: [
              const Icon(
                Icons.edit_outlined,
                size: 15,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Text(
                AppStrings.editorEdit,
                style: GoogleFonts.dmSans(fontSize: 13),
              ),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              const Icon(
                Icons.delete_outline_rounded,
                size: 15,
                color: AppColors.error,
              ),
              const SizedBox(width: 8),
              Text(
                AppStrings.editorDelete,
                style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.error),
              ),
            ],
          ),
        ),
      ],
      onSelected: (v) => v == 'edit' ? onEdit() : onDelete(),
    );
  }
}
