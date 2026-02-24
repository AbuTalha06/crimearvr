class Product {
  Product({
    required this.id,
    required this.userId,
    required this.name,
    required this.stock,
    required this.unitPrice,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String name;
  final int stock;
  final double unitPrice;
  final DateTime updatedAt;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'stock': stock,
      'unit_price': unitPrice,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      name: map['name'] as String,
      stock: (map['stock'] as num).toInt(),
      unitPrice: (map['unit_price'] as num).toDouble(),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}
