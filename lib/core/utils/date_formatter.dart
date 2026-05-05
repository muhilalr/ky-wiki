import 'package:intl/intl.dart';

/// Utility terpusat untuk format tanggal di seluruh KY-Wiki.
///
/// Semua format tanggal dikumpulkan di sini agar konsisten
/// dan mudah diubah tanpa cari-cari ke banyak file.
abstract final class DateFormatter {
  /// Format panjang: "20 April 2026"
  /// Dipakai di header artikel detail.
  static String long(DateTime dt) =>
      DateFormat('d MMMM yyyy', 'id_ID').format(dt.toLocal());

  /// Format pendek: "20 Apr 2026"
  /// Dipakai di card artikel, metadata ringkas.
  static String short(DateTime dt) =>
      DateFormat('d MMM yyyy', 'id_ID').format(dt.toLocal());

  /// Format relatif sederhana: "Hari ini", "Kemarin", "3 hari lalu", dst.
  /// Dipakai di badge "Baru Diperbarui".
  static String relative(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt.toLocal());

    if (diff.inDays == 0) return 'Hari ini';
    if (diff.inDays == 1) return 'Kemarin';
    if (diff.inDays < 7) return '${diff.inDays} hari lalu';
    if (diff.inDays < 30) return '${(diff.inDays / 7).floor()} minggu lalu';
    if (diff.inDays < 365) return '${(diff.inDays / 30).floor()} bulan lalu';
    return '${(diff.inDays / 365).floor()} tahun lalu';
  }

  /// Format ISO 8601 untuk dikirim ke API.
  static String toIso(DateTime dt) => dt.toUtc().toIso8601String();
}
