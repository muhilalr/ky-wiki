import 'package:flutter/material.dart';

/// Placeholder HomeScreen (Shell) — akan diisi sidebar + AppBar di tahap screens.
/// [child] adalah konten dari ShellRoute (ArticleDetailScreen / ArticleListScreen).
class HomeScreen extends StatelessWidget {
  final Widget child;
  const HomeScreen({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // Sidebar placeholder
          Container(
            width: 260,
            color: const Color(0xFFF0F2F5),
            child: const Center(
              child: Text(
                '📂 Sidebar\n(placeholder)',
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const VerticalDivider(width: 1),
          // Konten utama dari ShellRoute
          Expanded(child: child),
        ],
      ),
    );
  }
}
