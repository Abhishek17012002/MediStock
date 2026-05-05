/// User model mapped from MySQL users table
class AppUser {
  final int userId;
  final String name;
  final String? email;
  final String role; // OWNER / STAFF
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
      userId: json['user_id'] as int,
      name: json['name'] as String,
      email: json['email'] as String?,
      role: json['role'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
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

  bool get isOwner => role == 'OWNER';
  bool get isStaff => role == 'STAFF';

  AppUser copyWith({
    int? userId,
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
