/// Semua string statis KY-Wiki dikumpulkan di sini.
///
/// Manfaat:
/// - Mudah diubah tanpa cari-cari ke banyak file.
/// - Siap di-extend ke i18n (multi-bahasa) jika dibutuhkan nanti.
/// - Typo terdeteksi saat compile time, bukan runtime.

abstract final class AppStrings {
  // ── App Identity ───────────────────────────────────────────────────────────
  static const String appName = 'KY-Wiki';
  static const String appTagline = 'Portal Pengetahuan Internal KodingYuk';
  static const String appVersion = 'v1.0.0';
  static const String companyName = 'KodingYuk';

  // ── Auth ───────────────────────────────────────────────────────────────────
  static const String loginTitle = 'Masuk ke KY-Wiki';
  static const String loginSubtitle = 'Gunakan akun KodingYuk kamu';
  static const String emailLabel = 'Email';
  static const String emailHint = 'nama@kodingyuk.id';
  static const String passwordLabel = 'Password';
  static const String passwordHint = 'Masukkan password kamu';
  static const String loginButton = 'Masuk';
  static const String loggingIn = 'Sedang masuk...';
  static const String logoutButton = 'Keluar';
  static const String logoutConfirmTitle = 'Keluar dari KY-Wiki?';
  static const String logoutConfirmBody =
      'Sesi kamu akan diakhiri. Kamu bisa masuk lagi kapanpun.';
  static const String logoutConfirm = 'Ya, Keluar';
  static const String logoutCancel = 'Batal';

  // ── Validation Messages ────────────────────────────────────────────────────
  static const String validationEmailEmpty = 'Email tidak boleh kosong.';
  static const String validationEmailInvalid = 'Format email tidak valid.';
  static const String validationPasswordEmpty = 'Password tidak boleh kosong.';
  static const String validationPasswordShort = 'Password minimal 6 karakter.';

  // ── Navigation & Sidebar ──────────────────────────────────────────────────
  static const String navHome = 'Beranda';
  static const String navSearch = 'Cari Artikel';
  static const String navSettings = 'Pengaturan';

  // Kategori — harus sama persis dengan value "category" di JSON API
  static const String catKurikulum = 'Kurikulum & Tools';
  static const String catSistem = 'Sistem Internal';
  static const String catSOP = 'SOP & Operasional';

  static const List<String> allCategories = [catKurikulum, catSistem, catSOP];

  // ── Article Detail ─────────────────────────────────────────────────────────
  static const String articleAuthorPrefix = 'Ditulis oleh';
  static const String articleUpdatedPrefix = 'Diperbarui';
  static const String articleTagsLabel = 'Tag:';
  static const String articleNotFound = 'Artikel tidak ditemukan.';
  static const String articleLoadError =
      'Gagal memuat artikel. Periksa koneksi kamu.';
  static const String articleEmpty = 'Belum ada artikel di kategori ini.';

  // ── Editor (role: editor only) ─────────────────────────────────────────────
  static const String editorAddNew = 'Tambah Artikel Baru';
  static const String editorEdit = 'Edit Artikel';
  static const String editorDelete = 'Hapus Artikel';
  static const String editorDeleteConfirmTitle = 'Hapus artikel ini?';
  static const String editorDeleteConfirmBody =
      'Tindakan ini tidak dapat dibatalkan.';
  static const String editorDeleteConfirm = 'Hapus';
  static const String editorDeleteCancel = 'Batal';
  static const String editorSave = 'Simpan';
  static const String editorSaving = 'Menyimpan...';
  static const String editorCancel = 'Batal';
  static const String editorTitleLabel = 'Judul Artikel';
  static const String editorTitleHint = 'Masukkan judul artikel...';
  static const String editorCategoryLabel = 'Kategori';
  static const String editorContentLabel = 'Konten (Markdown)';
  static const String editorContentHint =
      '# Tulis konten artikel dalam format Markdown...';
  static const String editorTagsLabel = 'Tags';
  static const String editorTagsHint = 'kurikulum, kodyblocksjr, python...';
  static const String editorSaveSuccess = 'Artikel berhasil disimpan!';
  static const String editorSaveError = 'Gagal menyimpan artikel.';
  static const String editorDeleteSuccess = 'Artikel berhasil dihapus.';
  static const String editorDeleteError = 'Gagal menghapus artikel.';

  // ── Search ─────────────────────────────────────────────────────────────────
  static const String searchHint = 'Cari panduan, SOP, kurikulum...';
  static const String searchEmpty = 'Tidak ada hasil untuk';
  static const String searchEmptySuffix = 'Coba kata kunci yang berbeda.';
  static const String searchResultPrefix = 'Ditemukan';
  static const String searchResultSuffix = 'artikel';

  // ── Home / Dashboard ───────────────────────────────────────────────────────
  static const String homeWelcomePrefix = 'Halo,';
  static const String homeWelcomeSuffix = '👋';
  static const String homeSubtitle =
      'Temukan SOP, panduan kurikulum, dan sistem internal KodingYuk di sini.';
  static const String homeRecentLabel = 'Baru Diperbarui';
  static const String homeAllDocsLabel = 'Semua Dokumentasi';
  static const String homeTotalArticles = 'Total Artikel';
  static const String homeTotalCategories = 'Kategori';

  // ── Role Labels ────────────────────────────────────────────────────────────
  static const String roleEditor = 'Editor';
  static const String roleViewer = 'Viewer';
  static const String roleManagement = 'Manajemen';
  static const String roleHeadIntern = 'Head Intern';
  static const String roleTrainer = 'Trainer';
  static const String roleIntern = 'Intern';

  // ── General UI ────────────────────────────────────────────────────────────
  static const String buttonBack = 'Kembali';
  static const String buttonRetry = 'Coba Lagi';
  static const String buttonClose = 'Tutup';
  static const String loading = 'Memuat...';
  static const String noData = 'Tidak ada data.';
  static const String comingSoon = 'Segera hadir!';

  // ── Error Messages ────────────────────────────────────────────────────────
  static const String errorGeneric = 'Terjadi kesalahan. Silakan coba lagi.';
  static const String errorNetwork =
      'Tidak dapat terhubung ke server. Periksa koneksimu.';
  static const String errorUnauthorized = 'Sesi habis. Silakan masuk kembali.';
  static const String errorForbidden = 'Kamu tidak punya akses ke halaman ini.';
  static const String errorNotFound = 'Halaman tidak ditemukan.';

  // ── Snackbar / Toast ──────────────────────────────────────────────────────
  static const String snackCopied = 'Disalin ke clipboard!';
  static const String snackSessionExpired =
      'Sesi berakhir, silakan login ulang.';
}
