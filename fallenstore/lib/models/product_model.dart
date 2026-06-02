class ProductModel {
  final String id;
  final String name;
  final double price;
  final int stock;
  final String category;
  final String? imageUrl;
  final String? description;
  final DateTime createdAt;

  ProductModel({
    required this.id,
    required this.name,
    required this.price,
    required this.stock,
    required this.category,
    this.imageUrl,
    this.description,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'price': price,
        'stock': stock,
        'category': category,
        'imageUrl': imageUrl,
        'description': description,
        'createdAt': createdAt.toIso8601String(),
      };

  factory ProductModel.fromMap(Map<String, dynamic> map) => ProductModel(
        id: map['id'] ?? '',
        name: map['name'] ?? '',
        price: (map['price'] ?? 0).toDouble(),
        stock: (map['stock'] ?? 0).toInt(),
        category: map['category'] ?? '',
        imageUrl: map['imageUrl'],
        description: map['description'],
        createdAt: map['createdAt'] != null
            ? DateTime.parse(map['createdAt'])
            : DateTime.now(),
      );

  ProductModel copyWith({
    String? id,
    String? name,
    double? price,
    int? stock,
    String? category,
    String? imageUrl,
    String? description,
    DateTime? createdAt,
  }) =>
      ProductModel(
        id: id ?? this.id,
        name: name ?? this.name,
        price: price ?? this.price,
        stock: stock ?? this.stock,
        category: category ?? this.category,
        imageUrl: imageUrl ?? this.imageUrl,
        description: description ?? this.description,
        createdAt: createdAt ?? this.createdAt,
      );
}
