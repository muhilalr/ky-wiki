import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/debouncer.dart';
import '../../../providers/search_provider.dart';

/// Widget search bar yang bisa dipakai di AppBar atau sebagai field standalone.
///
/// Menggabungkan:
/// - [Debouncer] dari `core/utils/debouncer.dart`
/// - [SearchProvider] untuk state management
///
/// Tersedia dua variant:
/// - [SearchBarWidget]           → field standalone (dipakai di sidebar)
/// - [SearchBarWidget.appBar]    → versi compact untuk AppBar action
///
/// Contoh:
/// ```dart
/// // Sebagai action di AppBar
/// AppBar(actions: [SearchBarWidget.appBar(context)])
///
/// // Sebagai field di sidebar
/// SearchBarWidget(onResultTap: (article) => ...)
/// ```
class SearchBarWidget extends StatefulWidget {
  /// Dipanggil saat user memilih artikel dari hasil search.
  final void Function(String articleId, String category)? onResultTap;

  /// Apakah field ini dalam mode compact (AppBar)?
  final bool compact;

  const SearchBarWidget({super.key, this.onResultTap, this.compact = false});

  /// Factory untuk versi compact di AppBar.
  static Widget appBar(BuildContext context) {
    return SearchBarWidget(compact: true);
  }

  @override
  State<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget> {
  final _ctrl = TextEditingController();
  final _debouncer = Debouncer(delay: const Duration(milliseconds: 400));
  final _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(
      () => setState(() => _focused = _focusNode.hasFocus),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _debouncer.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onChanged(String val) {
    _debouncer.run(() => context.read<SearchProvider>().onQueryChanged(val));
    setState(() {}); // rebuild agar tombol clear muncul/hilang
  }

  void _clear() {
    _ctrl.clear();
    _debouncer.cancel();
    context.read<SearchProvider>().clearSearch();
    _focusNode.unfocus();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final search = context.watch<SearchProvider>();

    return SizedBox(
      width: widget.compact ? 260 : double.infinity,
      height: 38,
      child: TextField(
        controller: _ctrl,
        focusNode: _focusNode,
        onChanged: _onChanged,
        style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: AppStrings.searchHint,
          hintStyle: GoogleFonts.dmSans(
            fontSize: 13,
            color: AppColors.textDisabled,
          ),
          prefixIcon: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Icon(
              Icons.search_rounded,
              size: 18,
              color: _focused ? AppColors.primary : AppColors.textDisabled,
            ),
          ),
          prefixIconConstraints: const BoxConstraints(maxWidth: 40),
          suffixIcon: _buildSuffix(search),
          filled: true,
          fillColor: _focused ? AppColors.surface : AppColors.background,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 0,
            horizontal: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
          ),
        ),
      ),
    );
  }

  Widget? _buildSuffix(SearchProvider search) {
    if (search.isLoading) {
      return const Padding(
        padding: EdgeInsets.all(10),
        child: SizedBox(
          width: 14,
          height: 14,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.primary,
          ),
        ),
      );
    }

    if (_ctrl.text.isNotEmpty) {
      return IconButton(
        icon: const Icon(
          Icons.close_rounded,
          size: 16,
          color: AppColors.textDisabled,
        ),
        onPressed: _clear,
        style: IconButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: const Size(32, 32),
        ),
      );
    }

    return null;
  }
}
