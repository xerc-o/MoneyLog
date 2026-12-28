import '../models/transaction_model.dart';
import '../models/wishlist_model.dart';
import 'enums.dart';
import 'money.dart';

class BalanceSummary {
  const BalanceSummary({
    required this.openingSavingsBalance,
    required this.openingDailyBalance,
    required this.totalIncome,
    required this.totalExpense,
    required this.totalWishlistAllocated,
    required this.savingsIncome,
    required this.savingsExpense,
    required this.dailyIncome,
    required this.dailyExpense,
  });

  final int openingSavingsBalance;
  final int openingDailyBalance;
  final int totalIncome;
  final int totalExpense;
  final int totalWishlistAllocated;
  final int savingsIncome;
  final int savingsExpense;
  final int dailyIncome;
  final int dailyExpense;

  int get savingsBalance => openingSavingsBalance +
      savingsIncome -
      savingsExpense -
      totalWishlistAllocated;
  int get dailyBalance => openingDailyBalance + dailyIncome - dailyExpense;
  int get totalBalance => savingsBalance + dailyBalance;
  int get totalReserved => totalWishlistAllocated;
  int get safeToSpend => dailyBalance;
  int get totalProtected => 0;
  bool get isDippingIntoProtected => savingsBalance < 0 || dailyBalance < 0;
}

class DateRangeValue {
  const DateRangeValue({required this.start, required this.end});

  final DateTime start;
  final DateTime end;

  int get dayCount {
    final s = DateTime(start.year, start.month, start.day);
    final e = DateTime(end.year, end.month, end.day);
    return (e.difference(s).inDays + 1).clamp(1, 3660);
  }

  bool contains(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    final s = DateTime(start.year, start.month, start.day);
    final e = DateTime(end.year, end.month, end.day);
    return !d.isBefore(s) && !d.isAfter(e);
  }

  DateRangeValue previousPeriod() {
    final days = dayCount;
    final prevEnd = DateTime(start.year, start.month, start.day)
        .subtract(const Duration(days: 1));
    final prevStart = prevEnd.subtract(Duration(days: days - 1));
    return DateRangeValue(start: prevStart, end: prevEnd);
  }

  static DateRangeValue forOption(
    TimeRangeOption option, {
    DateRangeValue? custom,
    DateTime? now,
  }) {
    final ref = now ?? DateTime.now();
    switch (option) {
      case TimeRangeOption.thisMonth:
        return DateRangeValue(
          start: DateTime(ref.year, ref.month, 1),
          end: DateTime(ref.year, ref.month + 1, 0),
        );
      case TimeRangeOption.lastMonth:
        return DateRangeValue(
          start: DateTime(ref.year, ref.month - 1, 1),
          end: DateTime(ref.year, ref.month, 0),
        );
      case TimeRangeOption.custom:
        return custom ??
            DateRangeValue(
              start: DateTime(ref.year, ref.month, 1),
              end: DateTime(ref.year, ref.month + 1, 0),
            );
    }
  }
}

class CategoryTotal {
  const CategoryTotal({
    required this.categoryId,
    required this.total,
    required this.count,
  });

  final String categoryId;
  final int total;
  final int count;
}

class MonthlySummary {
  const MonthlySummary({
    required this.monthKey,
    required this.label,
    required this.income,
    required this.expense,
  });

  final String monthKey;
  final String label;
  final int income;
  final int expense;
  int get net => income - expense;
}

class AnalyticsData {
  const AnalyticsData({
    required this.range,
    required this.totalIncome,
    required this.totalExpense,
    required this.prevIncome,
    required this.prevExpense,
    required this.expenseByCategory,
    required this.incomeByCategory,
    required this.monthlySummaries,
    required this.largestExpense,
    required this.transactionCount,
  });

  final DateRangeValue range;
  final int totalIncome;
  final int totalExpense;
  final int prevIncome;
  final int prevExpense;
  final List<CategoryTotal> expenseByCategory;
  final List<CategoryTotal> incomeByCategory;
  final List<MonthlySummary> monthlySummaries;
  final TransactionModel? largestExpense;
  final int transactionCount;

  int get netCashflow => totalIncome - totalExpense;
  double get savingsRate =>
      totalIncome <= 0 ? 0 : ((totalIncome - totalExpense) / totalIncome) * 100;
  int get avgDailyExpense => (totalExpense / range.dayCount).round();
}

BalanceSummary computeBalanceSummary({
  required int openingSavingsBalance,
  required int openingDailyBalance,
  required List<TransactionModel> transactions,
  required List<WishlistModel> wishlists,
}) {
  var income = 0;
  var expense = 0;
  var savingsIncome = 0;
  var savingsExpense = 0;
  var dailyIncome = 0;
  var dailyExpense = 0;
  for (final tx in transactions) {
    if (tx.type == TransactionType.income) {
      income += tx.amount;
      if (tx.wallet == WalletType.savings) {
        savingsIncome += tx.amount;
      } else {
        dailyIncome += tx.amount;
      }
    } else {
      expense += tx.amount;
      if (tx.wallet == WalletType.savings) {
        savingsExpense += tx.amount;
      } else {
        dailyExpense += tx.amount;
      }
    }
  }

  final totalWishlistAllocated =
      wishlists.fold<int>(0, (sum, w) => sum + w.savedAmount);

  return BalanceSummary(
    openingSavingsBalance: openingSavingsBalance,
    openingDailyBalance: openingDailyBalance,
    totalIncome: income,
    totalExpense: expense,
    totalWishlistAllocated: totalWishlistAllocated,
    savingsIncome: savingsIncome,
    savingsExpense: savingsExpense,
    dailyIncome: dailyIncome,
    dailyExpense: dailyExpense,
  );
}

List<TransactionModel> filterTransactions({
  required List<TransactionModel> transactions,
  TransactionType? type,
  String? categoryId,
  DateRangeValue? range,
  String query = '',
  Map<String, String> categoryNames = const {},
}) {
  final q = query.trim().toLowerCase();
  return transactions.where((tx) {
    if (type != null && tx.type != type) return false;
    if (categoryId != null && tx.categoryId != categoryId) return false;
    if (range != null && !range.contains(Money.parseIsoDate(tx.date))) {
      return false;
    }
    if (q.isNotEmpty) {
      final noteMatch = tx.note.toLowerCase().contains(q);
      final catName = (categoryNames[tx.categoryId] ?? '').toLowerCase();
      final catMatch = catName.contains(q);
      if (!noteMatch && !catMatch) return false;
    }
    return true;
  }).toList();
}

Map<String, List<TransactionModel>> groupTransactionsByDay(
  List<TransactionModel> transactions,
) {
  final grouped = <String, List<TransactionModel>>{};
  for (final tx in transactions) {
    grouped.putIfAbsent(tx.date, () => []).add(tx);
  }
  final sortedKeys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));
  return {for (final k in sortedKeys) k: grouped[k]!};
}

AnalyticsData buildAnalytics({
  required List<TransactionModel> allTransactions,
  required DateRangeValue range,
}) {
  final current = filterTransactions(
    transactions: allTransactions,
    range: range,
  );
  final previous = filterTransactions(
    transactions: allTransactions,
    range: range.previousPeriod(),
  );

  var income = 0;
  var expense = 0;
  final expMap = <String, List<TransactionModel>>{};
  final incMap = <String, List<TransactionModel>>{};
  TransactionModel? largest;

  for (final tx in current) {
    if (tx.type == TransactionType.income) {
      income += tx.amount;
      incMap.putIfAbsent(tx.categoryId, () => []).add(tx);
    } else {
      expense += tx.amount;
      expMap.putIfAbsent(tx.categoryId, () => []).add(tx);
      if (largest == null || tx.amount > largest.amount) {
        largest = tx;
      }
    }
  }

  var prevIncome = 0;
  var prevExpense = 0;
  for (final tx in previous) {
    if (tx.type == TransactionType.income) {
      prevIncome += tx.amount;
    } else {
      prevExpense += tx.amount;
    }
  }

  List<CategoryTotal> toSortedTotals(Map<String, List<TransactionModel>> m) {
    final list = m.entries
        .map(
          (e) => CategoryTotal(
            categoryId: e.key,
            total: e.value.fold<int>(0, (s, tx) => s + tx.amount),
            count: e.value.length,
          ),
        )
        .toList();
    list.sort((a, b) => b.total.compareTo(a.total));
    return list;
  }

  // Ringkasan 6 bulan terakhir (atau sesuai data)
  final monthly = <String, ({int income, int expense})>{};
  for (final tx in allTransactions) {
    final key = tx.date.length >= 7 ? tx.date.substring(0, 7) : tx.date;
    final prev = monthly[key] ?? (income: 0, expense: 0);
    if (tx.type == TransactionType.income) {
      monthly[key] = (income: prev.income + tx.amount, expense: prev.expense);
    } else {
      monthly[key] = (income: prev.income, expense: prev.expense + tx.amount);
    }
  }
  final monthKeys = monthly.keys.toList()..sort((a, b) => b.compareTo(a));
  final monthlySummaries = monthKeys.take(6).map((key) {
    final parts = key.split('-');
    final y = parts.isNotEmpty ? int.tryParse(parts[0]) ?? 2026 : 2026;
    final m = parts.length > 1 ? int.tryParse(parts[1]) ?? 1 : 1;
    final v = monthly[key]!;
    return MonthlySummary(
      monthKey: key,
      label: Money.formatBulanTahun(DateTime(y, m, 1)),
      income: v.income,
      expense: v.expense,
    );
  }).toList();

  return AnalyticsData(
    range: range,
    totalIncome: income,
    totalExpense: expense,
    prevIncome: prevIncome,
    prevExpense: prevExpense,
    expenseByCategory: toSortedTotals(expMap),
    incomeByCategory: toSortedTotals(incMap),
    monthlySummaries: monthlySummaries,
    largestExpense: largest,
    transactionCount: current.length,
  );
}
