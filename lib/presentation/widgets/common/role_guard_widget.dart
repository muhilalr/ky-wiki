import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/auth_provider.dart';

/// Widget RBAC: tampilkan [child] hanya jika user punya role yang diizinkan.
///
/// Gunakan ini sebagai wrapper agar logika RBAC terpusat —
/// tidak tersebar di setiap screen dengan kondisi `if (auth.canEdit)`.
///
/// Contoh penggunaan:
/// ```dart
/// // Tombol hanya muncul untuk Editor
/// RoleGuardWidget(
///   editorOnly: true,
///   child: ElevatedButton(
///     onPressed: () => context.goToEditorNew(),
///     child: Text('Tambah Artikel'),
///   ),
/// ),
///
/// // Fallback untuk Viewer
/// RoleGuardWidget(
///   editorOnly: true,
///   fallback: Text('Kontak Editor untuk menambah artikel.'),
///   child: ElevatedButton(...),
/// ),
/// ```

class RoleGuardWidget extends StatelessWidget {
  /// Widget yang ditampilkan jika role sesuai.
  final Widget child;

  /// Jika true: hanya tampilkan untuk role Editor (Manajemen / Head Intern).
  /// Jika false: tampilkan untuk semua role yang login.
  final bool editorOnly;

  /// Widget alternatif jika role tidak sesuai.
  /// Default: [SizedBox.shrink] (tidak tampil sama sekali).
  final Widget? fallback;

  const RoleGuardWidget({
    super.key,
    required this.child,
    this.editorOnly = true,
    this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final hasAccess = editorOnly ? auth.canEdit : auth.isAuthenticated;

    if (hasAccess) return child;
    return fallback ?? const SizedBox.shrink();
  }
}

/// Variant: tampilkan [child] hanya untuk Viewer (Trainer / Intern).
/// Berguna untuk info/hint yang hanya relevan untuk pembaca biasa.
class ViewerOnlyWidget extends StatelessWidget {
  final Widget child;
  final Widget? fallback;

  const ViewerOnlyWidget({super.key, required this.child, this.fallback});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    // Tampilkan jika sudah login tapi bukan editor
    if (auth.isAuthenticated && !auth.canEdit) return child;
    return fallback ?? const SizedBox.shrink();
  }
}
