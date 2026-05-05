import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/user_role.dart';

/// Badge chip kecil yang menampilkan role user.
/// Warna otomatis menyesuaikan [UserRole].
class RoleBadgeWidget extends StatelessWidget {
  final UserRole role;
  const RoleBadgeWidget({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (role) {
      UserRole.management || UserRole.headIntern => (
        AppColors.roleBadgeEditor,
        AppColors.roleBadgeEditorText,
      ),
      _ => (AppColors.roleBadgeViewer, AppColors.roleBadgeViewerText),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        role.label,
        style: GoogleFonts.dmSans(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: fg,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}
