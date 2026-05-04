/// Enum peran pengguna untuk RBAC (Role-Based Access Control).
///
/// Hierarki akses:
///   management  → akses penuh (baca + edit + delete + tambah)
///   headIntern  → akses penuh (sama dengan management)
///   trainer     → akses viewer (baca saja)
///   intern      → akses viewer (baca saja)

enum UserRole {
  management,
  headIntern,
  trainer,
  intern;

  /// Apakah role ini punya hak edit/delete/tambah artikel?
  bool get isEditor =>
      this == UserRole.management || this == UserRole.headIntern;

  /// Apakah role ini hanya bisa baca?
  bool get isViewer => !isEditor;

  /// Label tampilan untuk badge UI.
  String get label => switch (this) {
    UserRole.management => 'Manajemen',
    UserRole.headIntern => 'Head Intern',
    UserRole.trainer => 'Trainer',
    UserRole.intern => 'Intern',
  };

  /// Nilai string untuk disimpan ke SharedPreferences.
  String get value =>
      name; // 'management' | 'headIntern' | 'trainer' | 'intern'

  /// Parse dari string yang tersimpan di SharedPreferences / JSON API.
  static UserRole fromString(String? value) => switch (value) {
    'management' => UserRole.management,
    'headIntern' => UserRole.headIntern,
    'trainer' => UserRole.trainer,
    _ => UserRole.intern, // default aman
  };
}
