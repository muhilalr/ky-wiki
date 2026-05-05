import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/article_model.dart';
import '../common/category_chip_widget.dart';

/// Card preview artikel — dipakai di mana saja daftar artikel ditampilkan.
///
/// Fitur:
/// - Hover animation (lift + border highlight)
/// - Chip kategori opsional via [showCategory]
/// - Excerpt bersih (Markdown syntax sudah dibersihkan)
/// - Avatar inisial author
/// - Tags (maks 3)
/// - Estimasi waktu baca

class ArticleCard extends StatefulWidget {
  final ArticleModel article;
  final VoidCallback onTap;

  /// Tampilkan chip kategori di atas judul (untuk mode "semua artikel").
  final bool showCategory;

  const ArticleCard({
    super.key,
    required this.article,
    required this.onTap,
    this.showCategory = false,
  });

  @override
  State<ArticleCard> createState() => _ArticleCardState();
}

class _ArticleCardState extends State<ArticleCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final a = widget.article;
    final theme = Theme.of(context);
    final dateStr = DateFormatter.short(a.lastUpdated);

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
              // ── Header: kategori (opsional) + estimasi baca ─────────────
              Row(
                children: [
                  if (widget.showCategory) ...[
                    CategoryChipWidget(category: a.category, small: true),
                    const SizedBox(width: 8),
                  ],
                  const Spacer(),
                  Icon(
                    Icons.schedule_rounded,
                    size: 13,
                    color: AppColors.textDisabled,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${a.readingTimeMinutes} menit baca',
                    style: GoogleFonts.dmSans(
                      fontSize: 11,
                      color: AppColors.textDisabled,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // ── Judul ───────────────────────────────────────────────────
              Text(
                a.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: _hovered ? AppColors.primary : AppColors.ink,
                  height: 1.3,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),

              // ── Excerpt ─────────────────────────────────────────────────
              Expanded(
                child: Text(
                  a.excerpt(),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.55,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 16),

              // ── Footer: avatar + author + tanggal ───────────────────────
              Row(
                children: [
                  // Avatar inisial
                  Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryLight,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        a.author.isNotEmpty ? a.author[0].toUpperCase() : '?',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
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
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    dateStr,
                    style: GoogleFonts.dmSans(
                      fontSize: 11,
                      color: AppColors.textDisabled,
                    ),
                  ),
                ],
              ),

              // ── Tags (maks 3) ────────────────────────────────────────────
              if (a.tags.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: a.tags.take(3).map((tag) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        '#$tag',
                        style: GoogleFonts.dmSans(
                          fontSize: 10,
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
    );
  }
}
