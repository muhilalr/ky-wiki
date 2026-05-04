import 'package:flutter/material.dart';

/// Palet warna utama KY-Wiki.
///
/// Arah desain: "Playful-Professional" — energik seperti semangat belajar,
/// tapi cukup rapi untuk dokumen SOP korporat.
///
/// Primary  → Biru elektrik  (kepercayaan, teknologi)
/// Accent   → Kuning matahari (semangat, highlight)
/// Surface  → Abu putih bersih (baca nyaman)
/// Success  → Hijau segar (status done, badge)
/// Error    → Merah tegas (validasi)

abstract final class AppColors {
  // ── Brand Primary ──────────────────────────────────────────────────────────
  /// Biru utama KodingYuk — dipakai di AppBar, tombol primer, link aktif.
  static const Color primary = Color(0xFF1A73E8);

  /// Biru lebih gelap untuk hover/pressed state.
  static const Color primaryDark = Color(0xFF1557B0);

  /// Biru sangat terang untuk background chip/badge kategori.
  static const Color primaryLight = Color(0xFFD6E4FF);

  /// Biru muda lembut untuk selected sidebar tile.
  static const Color primarySurface = Color(0xFFEEF4FF);

  // ── Accent ─────────────────────────────────────────────────────────────────
  /// Kuning matahari — highlight penting, badge "Baru", marker search.
  static const Color accent = Color(0xFFFFC107);

  /// Kuning lebih gelap untuk teks di atas background accent.
  static const Color accentDark = Color(0xFFE65100);

  /// Kuning pucat untuk background dekoratif.
  static const Color accentSurface = Color(0xFFFFF8E1);

  // ── Neutral / Grey Scale ───────────────────────────────────────────────────
  /// Hitam tinta — heading utama, teks tebal.
  static const Color ink = Color(0xFF0D1117);

  /// Abu gelap — body text paragraf.
  static const Color textPrimary = Color(0xFF1F2937);

  /// Abu medium — subtitle, metadata (author, tanggal).
  static const Color textSecondary = Color(0xFF6B7280);

  /// Abu muda — placeholder, disabled.
  static const Color textDisabled = Color(0xFFB0BAC9);

  // ── Surface / Background ───────────────────────────────────────────────────
  /// Putih bersih — background konten utama / card.
  static const Color surface = Color(0xFFFFFFFF);

  /// Putih abu sangat lembut — background halaman (scaffold).
  static const Color background = Color(0xFFF5F7FA);

  /// Abu garis — divider, border card, outline input.
  static const Color border = Color(0xFFE5E7EB);

  /// Abu sedikit lebih dalam — sidebar background.
  static const Color sidebarBackground = Color(0xFFF0F2F5);

  // ── Semantic ───────────────────────────────────────────────────────────────
  /// Hijau — status "Done", badge sukses, konfirmasi.
  static const Color success = Color(0xFF22C55E);

  /// Hijau muda — background chip success.
  static const Color successSurface = Color(0xFFDCFCE7);

  /// Merah — error, validasi, badge delete.
  static const Color error = Color(0xFFEF4444);

  /// Merah muda — background error/warning banner.
  static const Color errorSurface = Color(0xFFFEE2E2);

  /// Oranye — badge "Updated", warning ringan.
  static const Color warning = Color(0xFFF97316);

  /// Oranye muda — background chip warning.
  static const Color warningSurface = Color(0xFFFFF0E6);

  // ── Role Badge Colors ──────────────────────────────────────────────────────
  /// Background badge role Editor / Manajemen.
  static const Color roleBadgeEditor = Color(0xFFEDE9FE);

  /// Teks badge role Editor.
  static const Color roleBadgeEditorText = Color(0xFF7C3AED);

  /// Background badge role Viewer / Trainer.
  static const Color roleBadgeViewer = Color(0xFFE0F2FE);

  /// Teks badge role Viewer.
  static const Color roleBadgeViewerText = Color(0xFF0369A1);

  // ── Category Tag Colors ────────────────────────────────────────────────────
  /// Kurikulum & Tools
  static const Color catKurikulum = Color(0xFF6366F1);
  static const Color catKurikulumSurface = Color(0xFFEEF2FF);

  /// Sistem Internal
  static const Color catSistem = Color(0xFF0EA5E9);
  static const Color catSistemSurface = Color(0xFFE0F2FE);

  /// SOP & Operasional
  static const Color catSOP = Color(0xFF10B981);
  static const Color catSOPSurface = Color(0xFFD1FAE5);

  // ── Shadows ────────────────────────────────────────────────────────────────
  /// Bayangan tipis untuk card di surface terang.
  static List<BoxShadow> get cardShadow => [
    BoxShadow(
      color: const Color(0xFF1A73E8).withOpacity(0.06),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
    BoxShadow(
      color: Colors.black.withOpacity(0.04),
      blurRadius: 4,
      offset: const Offset(0, 1),
    ),
  ];

  /// Bayangan lebih tebal untuk elemen floating (FAB, dropdown).
  static List<BoxShadow> get elevatedShadow => [
    BoxShadow(
      color: const Color(0xFF1A73E8).withOpacity(0.15),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
    BoxShadow(
      color: Colors.black.withOpacity(0.08),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ];
}
