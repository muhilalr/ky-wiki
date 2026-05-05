import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../data/models/article_model.dart';
import '../../../providers/article_provider.dart';
import '../../../router/app_router.dart';

/// ArticleEditorScreen — form tambah / edit artikel.
/// - [articleId] null  → mode tambah baru
/// - [articleId] != null → mode edit (prefill dari ArticleProvider)
class ArticleEditorScreen extends StatefulWidget {
  final String? articleId;
  const ArticleEditorScreen({super.key, required this.articleId});

  @override
  State<ArticleEditorScreen> createState() => _ArticleEditorScreenState();
}

class _ArticleEditorScreenState extends State<ArticleEditorScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  final _tagsCtrl = TextEditingController();

  String _selectedCategory = AppStrings.catKurikulum;
  bool _isLoaded = false;

  // Tab controller untuk split editor / preview
  late final TabController _tabCtrl = TabController(length: 2, vsync: this);

  bool get _isNew => widget.articleId == null;

  @override
  void initState() {
    super.initState();
    if (!_isNew) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadExisting());
    } else {
      _isLoaded = true;
    }
  }

  void _loadExisting() {
    final provider = context.read<ArticleProvider>();
    final matches = provider.allArticles.where((a) => a.id == widget.articleId);
    final article = matches.isEmpty ? null : matches.first;

    if (article != null) {
      _titleCtrl.text = article.title;
      _contentCtrl.text = article.content;
      _tagsCtrl.text = article.tags.join(', ');
      _selectedCategory = article.category;
    }
    if (mounted) setState(() => _isLoaded = true);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    _tagsCtrl.dispose();
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<ArticleProvider>();
    final tags = _tagsCtrl.text
        .split(',')
        .map((t) => t.trim().toLowerCase())
        .where((t) => t.isNotEmpty)
        .toList();

    bool success;
    if (_isNew) {
      final newArticle = ArticleModel(
        id: 'doc-${DateTime.now().millisecondsSinceEpoch}',
        title: _titleCtrl.text.trim(),
        category: _selectedCategory,
        author: 'Kamu',
        content: _contentCtrl.text,
        tags: tags,
        lastUpdated: DateTime.now(),
      );
      success = await provider.addArticle(newArticle);
    } else {
      final existing = provider.allArticles.firstWhere(
        (a) => a.id == widget.articleId!,
      );
      success = await provider.updateArticle(
        existing.copyWith(
          title: _titleCtrl.text.trim(),
          category: _selectedCategory,
          content: _contentCtrl.text,
          tags: tags,
          lastUpdated: DateTime.now(),
        ),
      );
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? AppStrings.editorSaveSuccess
                : (provider.mutateError ?? AppStrings.editorSaveError),
          ),
          backgroundColor: success ? AppColors.success : AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      if (success) context.goToCategory(_selectedCategory);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ArticleProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(provider),
      body: !_isLoaded
          ? const Center(child: CircularProgressIndicator.adaptive())
          : Form(
              key: _formKey,
              child: Row(
                children: [
                  // ── Panel kiri: metadata form ──────────────────────────────
                  _MetadataPanel(
                    titleCtrl: _titleCtrl,
                    tagsCtrl: _tagsCtrl,
                    selectedCategory: _selectedCategory,
                    onCategoryChanged: (v) =>
                        setState(() => _selectedCategory = v!),
                  ),
                  // ── Panel kanan: konten editor + preview ──────────────────
                  Expanded(
                    child: _ContentPanel(
                      tabCtrl: _tabCtrl,
                      contentCtrl: _contentCtrl,
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  PreferredSizeWidget _buildAppBar(ArticleProvider provider) {
    return AppBar(
      backgroundColor: AppColors.surface,
      elevation: 0,
      scrolledUnderElevation: 1,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded),
        onPressed: () => context.pop(),
      ),
      title: Text(
        _isNew ? AppStrings.editorAddNew : AppStrings.editorEdit,
        style: GoogleFonts.plusJakartaSans(
          fontWeight: FontWeight.w700,
          fontSize: 18,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => context.pop(),
          child: Text(
            AppStrings.editorCancel,
            style: GoogleFonts.dmSans(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 8),
        ElevatedButton.icon(
          onPressed: provider.isMutating ? null : _save,
          icon: provider.isMutating
              ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.save_rounded, size: 16),
          label: Text(
            provider.isMutating
                ? AppStrings.editorSaving
                : AppStrings.editorSave,
          ),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        const SizedBox(width: 16),
      ],
    );
  }
}

// ── Metadata Panel ─────────────────────────────────────────────────────────────

class _MetadataPanel extends StatelessWidget {
  final TextEditingController titleCtrl;
  final TextEditingController tagsCtrl;
  final String selectedCategory;
  final void Function(String?) onCategoryChanged;

  const _MetadataPanel({
    required this.titleCtrl,
    required this.tagsCtrl,
    required this.selectedCategory,
    required this.onCategoryChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      height: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(right: BorderSide(color: AppColors.border)),
      ),
      padding: const EdgeInsets.all(24),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionLabel('Judul Artikel'),
            const SizedBox(height: 8),
            TextFormField(
              controller: titleCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: AppStrings.editorTitleHint,
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Judul tidak boleh kosong.'
                  : null,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 24),

            _SectionLabel('Kategori'),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: selectedCategory,
              decoration: const InputDecoration(),
              borderRadius: BorderRadius.circular(12),
              items: AppStrings.allCategories
                  .map(
                    (cat) => DropdownMenuItem(
                      value: cat,
                      child: Text(cat, style: GoogleFonts.dmSans(fontSize: 13)),
                    ),
                  )
                  .toList(),
              onChanged: onCategoryChanged,
            ),
            const SizedBox(height: 24),

            _SectionLabel('Tags'),
            const SizedBox(height: 4),
            Text(
              'Pisahkan dengan koma',
              style: GoogleFonts.dmSans(
                fontSize: 11,
                color: AppColors.textDisabled,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: tagsCtrl,
              decoration: const InputDecoration(
                hintText: AppStrings.editorTagsHint,
              ),
              style: GoogleFonts.dmSans(fontSize: 13),
            ),
            const SizedBox(height: 32),

            // Tips Markdown
            _MarkdownTips(),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: GoogleFonts.dmSans(
      fontSize: 11,
      fontWeight: FontWeight.w700,
      color: AppColors.textDisabled,
      letterSpacing: 1,
    ),
  );
}

class _MarkdownTips extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final tips = [
      ('# Heading 1', 'Heading besar'),
      ('## Heading 2', 'Heading sedang'),
      ('**teks**', 'Teks tebal'),
      ('*teks*', 'Teks miring'),
      ('`kode`', 'Inline code'),
      ('- item', 'Bullet list'),
      ('1. item', 'Numbered list'),
      ('> teks', 'Blockquote'),
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.code_rounded,
                size: 14,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Text(
                'Tips Markdown',
                style: GoogleFonts.dmSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...tips.map(
            (t) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primarySurface,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      t.$1,
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 10,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    t.$2,
                    style: GoogleFonts.dmSans(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Content Panel (Editor + Preview tab) ──────────────────────────────────────

class _ContentPanel extends StatelessWidget {
  final TabController tabCtrl;
  final TextEditingController contentCtrl;
  const _ContentPanel({required this.tabCtrl, required this.contentCtrl});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Tab bar
        Container(
          color: AppColors.surface,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: TabBar(
            controller: tabCtrl,
            isScrollable: true,
            labelStyle: GoogleFonts.dmSans(
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
            unselectedLabelStyle: GoogleFonts.dmSans(
              fontWeight: FontWeight.w400,
              fontSize: 13,
            ),
            tabs: const [
              Tab(text: 'Editor'),
              Tab(text: 'Preview'),
            ],
          ),
        ),
        const Divider(height: 1),

        // Tab views
        Expanded(
          child: TabBarView(
            controller: tabCtrl,
            children: [
              // ── Editor tab ───────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.all(20),
                child: TextFormField(
                  controller: contentCtrl,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 13,
                    height: 1.7,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: AppStrings.editorContentHint,
                    hintStyle: GoogleFonts.jetBrainsMono(
                      fontSize: 13,
                      color: AppColors.textDisabled,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: AppColors.background,
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Konten tidak boleh kosong.'
                      : null,
                ),
              ),

              // ── Preview tab ──────────────────────────────────────────────
              _MarkdownPreview(contentCtrl: contentCtrl),
            ],
          ),
        ),
      ],
    );
  }
}

class _MarkdownPreview extends StatefulWidget {
  final TextEditingController contentCtrl;
  const _MarkdownPreview({required this.contentCtrl});
  @override
  State<_MarkdownPreview> createState() => _MarkdownPreviewState();
}

class _MarkdownPreviewState extends State<_MarkdownPreview> {
  @override
  void initState() {
    super.initState();
    widget.contentCtrl.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    widget.contentCtrl.removeListener(_refresh);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Late import untuk menghindari circular — pakai import langsung
    if (widget.contentCtrl.text.isEmpty) {
      return Center(
        child: Text(
          'Mulai mengetik di tab Editor untuk melihat preview.',
          style: GoogleFonts.dmSans(
            color: AppColors.textDisabled,
            fontSize: 13,
          ),
        ),
      );
    }

    // Pakai Text biasa sebagai preview (flutter_markdown ada di article_detail_screen)
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          widget.contentCtrl.text,
          style: GoogleFonts.dmSans(
            fontSize: 14,
            height: 1.7,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
