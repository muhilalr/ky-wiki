import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../data/models/article_model.dart';

/// Tile kategori collapsible untuk sidebar.
///
/// Dipakai oleh [SidebarWidget] — dipecah ke file sendiri agar
/// sidebar tidak menjadi terlalu panjang dan mudah di-maintain.
///
/// Fitur:
/// - Header: icon berwarna + nama kategori + badge jumlah artikel + toggle
/// - Sub-item: daftar artikel dengan highlight item aktif
/// - Animasi expand/collapse via [AnimatedCrossFade]
class CategoryTile extends StatelessWidget {
  final String category;
  final int count;
  final bool isActive;
  final bool isExpanded;
  final List<ArticleModel> articles;
  final String currentPath;
  final VoidCallback onToggle;
  final VoidCallback onCategoryTap;
  final void Function(String articleId) onArticleTap;

  const CategoryTile({
    super.key,
    required this.category,
    required this.count,
    required this.isActive,
    required this.isExpanded,
    required this.articles,
    required this.currentPath,
    required this.onToggle,
    required this.onCategoryTap,
    required this.onArticleTap,
  });

  // ── Konfigurasi warna & ikon per kategori ──────────────────────────────────
  static (Color color, IconData icon) _config(String cat) => switch (cat) {
    AppStrings.catKurikulum => (AppColors.catKurikulum, Icons.school_rounded),
    AppStrings.catSistem => (AppColors.catSistem, Icons.dashboard_rounded),
    AppStrings.catSOP => (AppColors.catSOP, Icons.rule_folder_rounded),
    _ => (AppColors.primary, Icons.folder_rounded),
  };

  @override
  Widget build(BuildContext context) {
    final (color, icon) = _config(category);

    return Column(
      children: [
        // ── Header tile ────────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          child: InkWell(
            onTap: () {
              onToggle();
              onCategoryTap();
            },
            borderRadius: BorderRadius.circular(10),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              decoration: BoxDecoration(
                color: isActive ? color.withOpacity(0.08) : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  // Ikon kategori
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: isActive
                          ? color.withOpacity(0.15)
                          : AppColors.background,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Icon(
                      icon,
                      size: 16,
                      color: isActive ? color : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 10),

                  // Nama kategori
                  Expanded(
                    child: Text(
                      category,
                      style: GoogleFonts.dmSans(
                        fontSize: 13,
                        fontWeight: isActive
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isActive ? color : AppColors.textPrimary,
                      ),
                    ),
                  ),

                  // Badge jumlah artikel
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: isActive
                          ? color.withOpacity(0.15)
                          : AppColors.background,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$count',
                      style: GoogleFonts.dmSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isActive ? color : AppColors.textDisabled,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),

                  // Toggle icon
                  AnimatedRotation(
                    duration: const Duration(milliseconds: 200),
                    turns: isExpanded ? 0.5 : 0,
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: AppColors.textDisabled,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // ── Sub-items: daftar artikel ──────────────────────────────────────
        AnimatedCrossFade(
          duration: const Duration(milliseconds: 200),
          firstCurve: Curves.easeOut,
          secondCurve: Curves.easeIn,
          crossFadeState: isExpanded
              ? CrossFadeState.showFirst
              : CrossFadeState.showSecond,
          firstChild: _buildArticleList(color),
          secondChild: const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _buildArticleList(Color color) {
    if (articles.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(28, 4, 8, 8),
        child: Text(
          'Belum ada artikel',
          style: GoogleFonts.dmSans(
            fontSize: 11,
            color: AppColors.textDisabled,
            fontStyle: FontStyle.italic,
          ),
        ),
      );
    }

    return Column(
      children: articles.map((article) {
        final isSelected = currentPath.contains(article.id);
        return Padding(
          padding: const EdgeInsets.only(left: 24, right: 8, bottom: 1),
          child: InkWell(
            onTap: () => onArticleTap(article.id),
            borderRadius: BorderRadius.circular(8),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primarySurface
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: isSelected
                    ? Border.all(color: AppColors.primary.withOpacity(0.2))
                    : null,
              ),
              child: Row(
                children: [
                  // Dot indicator
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textDisabled,
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Judul artikel
                  Expanded(
                    child: Text(
                      article.title,
                      style: GoogleFonts.dmSans(
                        fontSize: 12,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
