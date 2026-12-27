class QuickAmountModel {
  const QuickAmountModel({
    required this.id,
    required this.amount,
    this.sortOrder = 0,
    required this.createdAt,
  });

  final String id;
  final int amount;
  final int sortOrder;
  final String createdAt;

  QuickAmountModel copyWith({
    int? amount,
    int? sortOrder,
  }) {
    return QuickAmountModel(
      id: id,
      amount: amount ?? this.amount,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'amount': amount,
        'sort_order': sortOrder,
        'created_at': createdAt,
      };

  factory QuickAmountModel.fromMap(Map<String, Object?> map) {
    return QuickAmountModel(
      id: map['id'] as String,
      amount: (map['amount'] as int?) ?? 0,
      sortOrder: (map['sort_order'] as int?) ?? 0,
      createdAt: (map['created_at'] as String?) ?? DateTime.now().toIso8601String(),
    );
  }
}
