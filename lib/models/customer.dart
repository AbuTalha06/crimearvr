class Customer {
  Customer({
    required this.id,
    required this.userId,
    required this.name,
    required this.phone,
  });

  final String id;
  final String userId;
  final String name;
  final String phone;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'phone': phone,
    };
  }

  factory Customer.fromMap(Map<String, dynamic> map) {
    return Customer(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      name: map['name'] as String,
      phone: map['phone'] as String,
    );
  }
}
