import 'dart:async';

/// Utility debouncer untuk menunda eksekusi fungsi.
///
/// Dipakai di search bar agar tidak hit API setiap keystroke.
///
/// Contoh penggunaan:
/// ```dart
/// final _debouncer = Debouncer(delay: Duration(milliseconds: 400));
///
/// // Di onChanged TextField:
/// _debouncer.run(() => context.read<SearchProvider>().onQueryChanged(val));
///
/// // Di dispose():
/// _debouncer.dispose();
/// ```
class Debouncer {
  final Duration delay;
  Timer? _timer;

  Debouncer({this.delay = const Duration(milliseconds: 400)});

  /// Jalankan [action] setelah [delay] berlalu tanpa panggilan baru.
  /// Jika dipanggil lagi sebelum delay habis, timer di-reset.
  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }

  /// Batalkan timer yang sedang berjalan.
  void cancel() => _timer?.cancel();

  /// Wajib dipanggil di dispose() widget/provider yang menggunakan ini.
  void dispose() {
    _timer?.cancel();
    _timer = null;
  }

  /// Apakah ada timer yang sedang aktif?
  bool get isActive => _timer?.isActive ?? false;
}

// typedef agar import lebih ringkas di widget
typedef VoidCallback = void Function();
