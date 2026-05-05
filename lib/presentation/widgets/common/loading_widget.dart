import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../../core/constants/app_colors.dart';

/// Kumpulan widget loading untuk berbagai konteks di KY-Wiki.
///
/// Gunakan:
/// - [LoadingWidget.spinner]        → loading sederhana (center spinner)
/// - [LoadingWidget.articleList]    → skeleton grid artikel
/// - [LoadingWidget.articleDetail]  → skeleton halaman detail
/// - [LoadingWidget.sidebar]        → skeleton sidebar

abstract final class LoadingWidget {
  // ── Spinner sederhana ────────────────────────────────────────────────────

  static Widget spinner({String? label}) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircularProgressIndicator.adaptive(
          valueColor: AlwaysStoppedAnimation(AppColors.primary),
        ),
        if (label != null) ...[
          const SizedBox(height: 16),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    ),
  );

  // ── Skeleton grid artikel (list screen) ──────────────────────────────────

  static Widget articleList() => GridView.builder(
    padding: const EdgeInsets.all(24),
    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 380,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.35,
    ),
    itemCount: 6,
    itemBuilder: (_, __) => const _SkeletonCard(),
  );

  // ── Skeleton halaman detail ───────────────────────────────────────────────

  static Widget articleDetail() => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(40, 36, 40, 64),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SkeletonBox(width: 120, height: 24, radius: 20),
        const SizedBox(height: 16),
        _SkeletonBox(width: double.infinity, height: 36, radius: 8),
        const SizedBox(height: 8),
        _SkeletonBox(width: 300, height: 36, radius: 8),
        const SizedBox(height: 20),
        Row(
          children: [
            _SkeletonBox(width: 32, height: 32, radius: 8),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SkeletonBox(width: 120, height: 14, radius: 4),
                const SizedBox(height: 4),
                _SkeletonBox(width: 160, height: 11, radius: 4),
              ],
            ),
          ],
        ),
        const SizedBox(height: 32),
        const Divider(),
        const SizedBox(height: 32),
        // Paragraf skeleton
        ...List.generate(
          5,
          (i) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _SkeletonBox(
              width: i == 4 ? 220 : double.infinity,
              height: 16,
              radius: 4,
            ),
          ),
        ),
      ],
    ),
  );

  // ── Skeleton sidebar ──────────────────────────────────────────────────────

  static Widget sidebar() => Padding(
    padding: const EdgeInsets.all(12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SkeletonBox(width: double.infinity, height: 36, radius: 10),
        const SizedBox(height: 16),
        ...List.generate(
          3,
          (i) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _SkeletonBox(width: double.infinity, height: 44, radius: 10),
          ),
        ),
      ],
    ),
  );
}

// ── Skeleton primitives ───────────────────────────────────────────────────────

class _SkeletonBox extends StatelessWidget {
  final double width;
  final double height;
  final double radius;

  const _SkeletonBox({
    required this.width,
    required this.height,
    required this.radius,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.border,
      highlightColor: AppColors.background,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.border,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.border,
      highlightColor: AppColors.background,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SkeletonBox(width: 100, height: 20, radius: 20),
            const SizedBox(height: 12),
            _SkeletonBox(width: double.infinity, height: 16, radius: 4),
            const SizedBox(height: 6),
            _SkeletonBox(width: 200, height: 16, radius: 4),
            const SizedBox(height: 12),
            _SkeletonBox(width: double.infinity, height: 12, radius: 4),
            const SizedBox(height: 4),
            _SkeletonBox(width: double.infinity, height: 12, radius: 4),
            const Spacer(),
            Row(
              children: [
                _SkeletonBox(width: 24, height: 24, radius: 12),
                const SizedBox(width: 8),
                _SkeletonBox(width: 80, height: 12, radius: 4),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
