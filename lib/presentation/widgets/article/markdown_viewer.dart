import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_colors.dart';

/// Widget wrapper [MarkdownBody] dengan stylesheet yang sudah dikonfigurasi
/// sesuai desain KY-Wiki.
///
/// Gunakan di mana saja konten Markdown perlu dirender:
/// - [ArticleDetailScreen] untuk konten artikel
/// - [ArticleEditorScreen] tab Preview
///
/// Contoh:
/// ```dart
/// MarkdownViewer(data: article.content)
/// MarkdownViewer(data: article.content, selectable: false)
/// ```
class MarkdownViewer extends StatelessWidget {
  /// Konten Markdown mentah dari API.
  final String data;

  /// Apakah teks bisa diseleksi? Default true (untuk artikel detail).
  final bool selectable;

  /// Padding sekitar konten. Default EdgeInsets.zero.
  final EdgeInsets padding;

  const MarkdownViewer({
    super.key,
    required this.data,
    this.selectable = true,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: MarkdownBody(
        data: data,
        selectable: selectable,
        styleSheet: _buildStyleSheet(),
        onTapLink: _onTapLink,
        // Builder kustom untuk code block
        builders: {'code': _CodeBlockBuilder()},
      ),
    );
  }

  Future<void> _onTapLink(String text, String? href, String title) async {
    if (href == null) return;
    final uri = Uri.tryParse(href);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  MarkdownStyleSheet _buildStyleSheet() {
    return MarkdownStyleSheet(
      // ── Heading ──────────────────────────────────────────────────────────
      h1: GoogleFonts.plusJakartaSans(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        color: AppColors.ink,
        height: 1.3,
      ),
      h2: GoogleFonts.plusJakartaSans(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
        height: 1.35,
      ),
      h3: GoogleFonts.plusJakartaSans(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        height: 1.4,
      ),
      h4: GoogleFonts.plusJakartaSans(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),

      // ── Body ──────────────────────────────────────────────────────────────
      p: GoogleFonts.dmSans(
        fontSize: 15,
        color: AppColors.textPrimary,
        height: 1.75,
      ),
      strong: GoogleFonts.dmSans(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
      ),
      em: GoogleFonts.dmSans(
        fontSize: 15,
        fontStyle: FontStyle.italic,
        color: AppColors.textPrimary,
      ),

      // ── Code ──────────────────────────────────────────────────────────────
      code: GoogleFonts.jetBrainsMono(
        fontSize: 13,
        color: AppColors.primary,
        backgroundColor: AppColors.primarySurface,
      ),
      codeblockPadding: const EdgeInsets.all(20),
      codeblockDecoration: BoxDecoration(
        color: const Color(0xFF0D1117),
        borderRadius: BorderRadius.circular(12),
      ),

      // ── Blockquote ────────────────────────────────────────────────────────
      blockquote: GoogleFonts.dmSans(
        fontSize: 14,
        color: AppColors.textPrimary,
        fontStyle: FontStyle.italic,
      ),
      blockquotePadding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      blockquoteDecoration: BoxDecoration(
        color: AppColors.accentSurface,
        borderRadius: BorderRadius.circular(8),
        border: const Border(
          left: BorderSide(color: AppColors.accent, width: 4),
        ),
      ),

      // ── List ──────────────────────────────────────────────────────────────
      listBullet: GoogleFonts.dmSans(fontSize: 15, color: AppColors.primary),
      listIndent: 24,

      // ── Table ─────────────────────────────────────────────────────────────
      tableHead: GoogleFonts.dmSans(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
      tableBody: GoogleFonts.dmSans(fontSize: 13, color: AppColors.textPrimary),
      tableBorder: TableBorder.all(
        color: AppColors.border,
        borderRadius: BorderRadius.circular(8),
      ),
      tableHeadAlign: TextAlign.left,
      tableCellsPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),

      // ── Divider ───────────────────────────────────────────────────────────
      horizontalRuleDecoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border, width: 1)),
      ),

      // ── Spacing ───────────────────────────────────────────────────────────
      blockSpacing: 16,
      listBulletPadding: const EdgeInsets.only(right: 8),
      h1Padding: const EdgeInsets.only(top: 8, bottom: 4),
      h2Padding: const EdgeInsets.only(top: 8, bottom: 4),
      h3Padding: const EdgeInsets.only(top: 4),
    );
  }
}

// ── Custom code block builder ─────────────────────────────────────────────────

/// Builder kustom untuk blok kode agar bisa menambahkan tombol copy.
class _CodeBlockBuilder extends MarkdownElementBuilder {
  @override
  Widget? visitElementAfter(element, preferredStyle) {
    final code = element.textContent;
    return _CodeBlock(code: code);
  }
}

class _CodeBlock extends StatefulWidget {
  final String code;
  const _CodeBlock({required this.code});

  @override
  State<_CodeBlock> createState() => _CodeBlockState();
}

class _CodeBlockState extends State<_CodeBlock> {
  bool _copied = false;

  Future<void> _copy() async {
    // Salin ke clipboard
    // await Clipboard.setData(ClipboardData(text: widget.code));
    setState(() => _copied = true);
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _copied = false);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1117),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          // ── Kode ──────────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 56, 20),
            child: SelectableText(
              widget.code,
              style: GoogleFonts.jetBrainsMono(
                fontSize: 13,
                color: const Color(0xFFE6EDF3),
                height: 1.6,
              ),
            ),
          ),

          // ── Tombol copy ───────────────────────────────────────────────────
          Positioned(
            top: 10,
            right: 10,
            child: Tooltip(
              message: _copied ? 'Tersalin!' : 'Salin kode',
              child: InkWell(
                onTap: _copy,
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    _copied ? Icons.check_rounded : Icons.copy_rounded,
                    size: 14,
                    color: _copied ? AppColors.success : Colors.white60,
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
