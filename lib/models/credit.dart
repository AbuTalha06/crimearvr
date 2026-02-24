class Credit {
  Credit({
    required this.id,
    required this.userId,
    required this.customerId,
    required this.amount,
    required this.isSettled,
    required this.note,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String customerId;
  final double amount;
  final bool isSettled;
  final String note;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'customer_id': customerId,
      'amount': amount,
      'is_settled': isSettled,
      'note': note,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Credit.fromMap(Map<String, dynamic> map) {
    return Credit(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      customerId: map['customer_id'] as String,
      amount: (map['amount'] as num).toDouble(),
      isSettled: map['is_settled'] as bool,
      note: map['note'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
