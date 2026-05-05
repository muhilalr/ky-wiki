import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';

/// Chip berwarna untuk label kategori artikel.
/// Warna menyesuaikan nama kategori secara otomatis.
class CategoryChipWidget extends StatelessWidget {
  final String category;
  final bool small;
  const CategoryChipWidget({
    super.key,
    required this.category,
    this.small = false,
  });

  static (Color bg, Color fg, IconData icon) _resolve(String cat) =>
      switch (cat) {
        AppStrings.catKurikulum => (
          AppColors.catKurikulumSurface,
          AppColors.catKurikulum,
          Icons.school_rounded,
        ),
        AppStrings.catSistem => (
          AppColors.catSistemSurface,
          AppColors.catSistem,
          Icons.dashboard_rounded,
        ),
        AppStrings.catSOP => (
          AppColors.catSOPSurface,
          AppColors.catSOP,
          Icons.rule_folder_rounded,
        ),
        _ => (
          AppColors.primarySurface,
          AppColors.primary,
          Icons.article_rounded,
        ),
      };

  @override
  Widget build(BuildContext context) {
    final (bg, fg, icon) = _resolve(category);
    final fontSize = small ? 10.0 : 12.0;
    final iconSize = small ? 11.0 : 13.0;
    final padH = small ? 8.0 : 10.0;
    final padV = small ? 2.0 : 4.0;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: padH, vertical: padV),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: iconSize, color: fg),
          const SizedBox(width: 4),
          Text(
            category,
            style: GoogleFonts.dmSans(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
