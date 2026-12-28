import '../models/category_model.dart';
import 'enums.dart';

/// Kategori bawaan. Semua ikon ditampilkan ungu (#280155) di UI.
List<CategoryModel> buildDefaultCategories() {
  final now = DateTime.now().toIso8601String();
  CategoryModel cat(
    String id,
    String name,
    TransactionType type,
    String icon,
    int order,
  ) => CategoryModel(
    id: id,
    name: name,
    type: type,
    iconKey: icon,
    colorHex: '#280155',
    isDefault: true,
    sortOrder: order,
    createdAt: now,
  );
  return [
    cat(
      'sys-makan-jajan',
      'Makan & jajan',
      TransactionType.expense,
      'restaurant',
      1,
    ),
    cat(
      'sys-belanja-dapur',
      'Belanja dapur',
      TransactionType.expense,
      'shopping_basket',
      2,
    ),
    cat(
      'sys-transport',
      'Transport',
      TransactionType.expense,
      'directions_car',
      3,
    ),
    cat('sys-tagihan', 'Tagihan', TransactionType.expense, 'receipt', 4),
    cat('sys-kesehatan', 'Kesehatan', TransactionType.expense, 'medical', 5),
    cat(
      'sys-refreshing',
      'Refreshing',
      TransactionType.expense,
      'refreshing',
      6,
    ),
    cat(
      'sys-tak-terduga-keluar',
      'Tak terduga',
      TransactionType.expense,
      'unexpected',
      7,
    ),
    cat('sys-lainnya-keluar', 'Lainnya', TransactionType.expense, 'more', 99),
    cat('sys-gaji', 'Gaji', TransactionType.income, 'payments', 1),
    cat('sys-hadiah', 'Hadiah', TransactionType.income, 'gift', 2),
    cat(
      'sys-tak-terduga-masuk',
      'Tak terduga',
      TransactionType.income,
      'unexpected_income',
      3,
    ),
    cat('sys-lainnya-masuk', 'Lainnya', TransactionType.income, 'more', 99),
  ];
}
