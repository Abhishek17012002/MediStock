/// Owner model mapped from MySQL owners table
class Owner {
  final int ownerId;
  final String name;
  final String email;
  final String? phone;
  final String? shopName;
  final String? shopAddress;
  final String? licenseNumber;
  final String? gstNumber;
  final DateTime createdAt;

  const Owner({
    required this.ownerId,
    required this.name,
    required this.email,
    this.phone,
    this.shopName,
    this.shopAddress,
    this.licenseNumber,
    this.gstNumber,
    required this.createdAt,
  });

  factory Owner.fromJson(Map<String, dynamic> json) {
    return Owner(
      ownerId: json['owner_id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      shopName: json['shop_name'] as String?,
      shopAddress: json['shop_address'] as String?,
      licenseNumber: json['license_number'] as String?,
      gstNumber: json['gst_number'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'owner_id': ownerId,
      'name': name,
      'email': email,
      'phone': phone,
      'shop_name': shopName,
      'shop_address': shopAddress,
      'license_number': licenseNumber,
      'gst_number': gstNumber,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Owner copyWith({
    int? ownerId,
    String? name,
    String? email,
    String? phone,
    String? shopName,
    String? shopAddress,
    String? licenseNumber,
    String? gstNumber,
    DateTime? createdAt,
  }) {
    return Owner(
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      shopName: shopName ?? this.shopName,
      shopAddress: shopAddress ?? this.shopAddress,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      gstNumber: gstNumber ?? this.gstNumber,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
