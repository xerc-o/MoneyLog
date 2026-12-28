import '../core/enums.dart';

class TransactionModel {
  const TransactionModel({
    required this.id,
    required this.type,
    this.wallet = WalletType.daily,
    required this.amount,
    required this.categoryId,
    required this.date,
    this.note = '',
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final TransactionType type;
  final WalletType wallet;
  final int amount;
  final String categoryId;
  final String date; // ISO-8601 yyyy-MM-dd
  final String note;
  final String createdAt;
  final String updatedAt;

  TransactionModel copyWith({
    TransactionType? type,
    WalletType? wallet,
    int? amount,
    String? categoryId,
    String? date,
    String? note,
    String? updatedAt,
  }) {
    return TransactionModel(
      id: id,
      type: type ?? this.type,
      wallet: wallet ?? this.wallet,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      date: date ?? this.date,
      note: note ?? this.note,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'type': type.dbValue,
        'wallet': wallet.dbValue,
        'amount': amount,
        'category_id': categoryId,
        'date': date,
        'note': note,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  factory TransactionModel.fromMap(Map<String, Object?> map) {
    return TransactionModel(
      id: map['id'] as String,
      type: TransactionType.fromDb(map['type'] as String),
      wallet: WalletType.fromDb((map['wallet'] as String?) ?? 'daily'),
      amount: map['amount'] as int,
      categoryId: map['category_id'] as String,
      date: map['date'] as String,
      note: (map['note'] as String?) ?? '',
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }
}
