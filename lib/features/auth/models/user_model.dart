/// AppUser model mapped for legacy & session support
class AppUser {
  final dynamic userId;
  final String name;
  final String? email;
  final String role; // OWNER / STAFF / ADMIN / CASHIER / PHARMACIST
  final DateTime createdAt;

  const AppUser({
    required this.userId,
    required this.name,
    this.email,
    required this.role,
    required this.createdAt,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      userId: json['user_id'] ?? json['id'] ?? 1,
      name: json['name'] as String? ?? json['full_name'] as String? ?? 'User',
      email: json['email'] as String?,
      role: json['role'] as String? ?? 'STAFF',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'name': name,
      'email': email,
      'role': role,
      'created_at': createdAt.toIso8601String(),
    };
  }

  bool get isOwner => role == 'OWNER' || role == 'admin';
  bool get isStaff => role == 'STAFF' || role == 'staff';

  AppUser copyWith({
    dynamic userId,
    String? name,
    String? email,
    String? role,
    DateTime? createdAt,
  }) {
    return AppUser(
      userId: userId ?? this.userId,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
