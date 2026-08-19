/// Staff model mapped from MySQL staff table
class Staff {
  final int staffId;
  final int ownerId;
  final String name;
  final String role; // Admin / Cashier / Manager
  final String? phone;

  const Staff({
    required this.staffId,
    required this.ownerId,
    required this.name,
    required this.role,
    this.phone,
  });

  factory Staff.fromJson(Map<String, dynamic> json) {
    return Staff(
      staffId: json['staff_id'] as int,
      ownerId: json['owner_id'] as int,
      name: json['name'] as String,
      role: json['role'] as String,
      phone: json['phone'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'staff_id': staffId,
      'owner_id': ownerId,
      'name': name,
      'role': role,
      'phone': phone,
    };
  }

  Staff copyWith({
    int? staffId,
    int? ownerId,
    String? name,
    String? role,
    String? phone,
  }) {
    return Staff(
      staffId: staffId ?? this.staffId,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      role: role ?? this.role,
      phone: phone ?? this.phone,
    );
  }
}
