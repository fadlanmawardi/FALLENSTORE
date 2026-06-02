class CustomerModel {
  final String id;
  final String name;
  final String? phone;
  final String? email;
  final double totalSpent;
  final DateTime createdAt;

  CustomerModel({
    required this.id,
    required this.name,
    this.phone,
    this.email,
    this.totalSpent = 0,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'phone': phone,
        'email': email,
        'totalSpent': totalSpent,
        'createdAt': createdAt.toIso8601String(),
      };

  CustomerModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    double? totalSpent,
    DateTime? createdAt,
  }) =>
      CustomerModel(
        id: id ?? this.id,
        name: name ?? this.name,
        phone: phone ?? this.phone,
        email: email ?? this.email,
        totalSpent: totalSpent ?? this.totalSpent,
        createdAt: createdAt ?? this.createdAt,
      );

  factory CustomerModel.fromMap(Map<String, dynamic> map) => CustomerModel(
        id: map['id'] ?? '',
        name: map['name'] ?? '',
        phone: map['phone'],
        email: map['email'],
        totalSpent: (map['totalSpent'] ?? 0).toDouble(),
        createdAt: map['createdAt'] != null
            ? DateTime.parse(map['createdAt'])
            : DateTime.now(),
      );
}
