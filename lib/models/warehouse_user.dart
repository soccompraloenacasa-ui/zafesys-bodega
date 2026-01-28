class WarehouseUser {
  final int id;
  final String name;
  final String? email;
  final String? phone;
  final bool isActive;

  WarehouseUser({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    this.isActive = true,
  });

  factory WarehouseUser.fromJson(Map<String, dynamic> json) {
    return WarehouseUser(
      id: json['id'] ?? 0,
      name: json['full_name'] ?? json['name'] ?? 'Sin nombre',
      email: json['email'],
      phone: json['phone'],
      isActive: json['is_active'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'is_active': isActive,
    };
  }
}
