/// Supplier model mapped from MySQL suppliers table
class Supplier {
  final int supplierId;
  final String name;
  final String? phone;
  final String? address;

  const Supplier({
    required this.supplierId,
    required this.name,
    this.phone,
    this.address,
  });

  factory Supplier.fromJson(Map<String, dynamic> json) {
    return Supplier(
      supplierId: json['supplier_id'] as int,
      name: json['name'] as String,
      phone: json['phone'] as String?,
      address: json['address'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'supplier_id': supplierId,
      'name': name,
      'phone': phone,
      'address': address,
    };
  }

  Supplier copyWith({int? supplierId, String? name, String? phone, String? address}) {
    return Supplier(
      supplierId: supplierId ?? this.supplierId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
    );
  }
}

/// Customer model mapped from MySQL customers table
class Customer {
  final int customerId;
  final String name;
  final String? phone;
  final String? address;

  const Customer({
    required this.customerId,
    required this.name,
    this.phone,
    this.address,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      customerId: json['customer_id'] as int,
      name: json['name'] as String,
      phone: json['phone'] as String?,
      address: json['address'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'customer_id': customerId,
      'name': name,
      'phone': phone,
      'address': address,
    };
  }

  Customer copyWith({int? customerId, String? name, String? phone, String? address}) {
    return Customer(
      customerId: customerId ?? this.customerId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
    );
  }
}
