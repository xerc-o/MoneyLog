enum TransactionType {
  expense,
  income;

  String get dbValue => name;

  String get label => switch (this) {
        TransactionType.expense => 'Pengeluaran',
        TransactionType.income => 'Pemasukan',
      };

  static TransactionType fromDb(String value) {
    return value == 'income' ? TransactionType.income : TransactionType.expense;
  }

}

enum WalletType {
  savings('savings', 'Dana Simpan'),
  daily('daily', 'Dompet Harian');

  const WalletType(this.dbValue, this.label);
  final String dbValue;
  final String label;

  static WalletType fromDb(String value) =>
      value == 'savings' ? WalletType.savings : WalletType.daily;
}

enum TimeRangeOption {
  thisMonth,
  lastMonth,
  custom;

  String get label => switch (this) {
        TimeRangeOption.thisMonth => 'Bulan ini',
        TimeRangeOption.lastMonth => 'Bulan lalu',
        TimeRangeOption.custom => 'Pilih tanggal',
      };
}

enum WishlistPriority {
  high(1, 'Tinggi'),
  medium(2, 'Sedang'),
  low(3, 'Rendah');

  const WishlistPriority(this.value, this.label);

  final int value;
  final String label;

  static WishlistPriority fromValue(int value) {
    return switch (value) {
      1 => WishlistPriority.high,
      3 => WishlistPriority.low,
      _ => WishlistPriority.medium,
    };
  }
}
