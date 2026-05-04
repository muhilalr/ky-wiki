import 'package:equatable/equatable.dart';
import 'user_role.dart';

/// Model data user yang sedang login.
///
/// Disimpan di SharedPreferences setelah login berhasil,
/// dan dibaca kembali saat app dibuka (session restore).
///
/// Field `role` menentukan tampilan UI via RBAC:
///   - isEditor → tampilkan tombol Edit / Delete / Add New
///   - isViewer → mode baca saja

class UserModel extends Equatable {
  final String id;
  final String name;
  final String email;
  final UserRole role;

  /// URL foto profil (opsional — null jika tidak ada).
  final String? avatarUrl;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.avatarUrl,
  });

  // ── Computed helpers ────────────────────────────────────────────────────────

  /// Inisial nama untuk avatar fallback (misal: "Sylvia Syamira" → "SS").
  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
  }

  /// Apakah user bisa edit/delete/tambah artikel?
  bool get canEdit => role.isEditor;

  // ── Serialization ───────────────────────────────────────────────────────────

  /// Dari JSON API (response login).
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      role: UserRole.fromString(json['role'] as String?),
      avatarUrl: json['avatar_url'] as String?,
    );
  }

  /// Ke Map untuk disimpan ke SharedPreferences (via jsonEncode).
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'role': role.value,
    'avatar_url': avatarUrl,
  };

  // ── Mock users untuk development ────────────────────────────────────────────

  /// Mock user dengan role Editor (Manajemen) — bisa tambah/edit/hapus artikel.
  static const UserModel mockEditor = UserModel(
    id: 'usr-001',
    name: 'Sylvia Syamira Putri',
    email: 'sylvia@kodingyuk.id',
    role: UserRole.management,
  );

  /// Mock user dengan role Viewer (Trainer) — hanya bisa baca.
  static const UserModel mockViewer = UserModel(
    id: 'usr-002',
    name: 'Budi Trainer',
    email: 'budi@kodingyuk.id',
    role: UserRole.trainer,
  );

  /// Mock user Head Intern — bisa edit juga.
  static const UserModel mockHeadIntern = UserModel(
    id: 'usr-003',
    name: 'Aril Head Intern',
    email: 'aril@kodingyuk.id',
    role: UserRole.headIntern,
  );

  // ── Utility ─────────────────────────────────────────────────────────────────

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    UserRole? role,
    String? avatarUrl,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }

  @override
  List<Object?> get props => [id, name, email, role, avatarUrl];

  @override
  String toString() => 'UserModel(id: $id, name: $name, role: ${role.value})';
}
