import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../core/enums.dart';
import '../core/transaction_logic.dart';
import '../data/database_helper.dart';
import '../models/category_model.dart';
import '../models/profile_model.dart';
import '../models/protected_fund_model.dart';
import '../models/quick_amount_model.dart';
import '../models/transaction_model.dart';
import '../models/wishlist_model.dart';

const _uuid = Uuid();

final databaseProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper.instance;
});

// --- Profile ---
class ProfileNotifier extends AsyncNotifier<ProfileModel> {
  @override
  Future<ProfileModel> build() => ref.read(databaseProvider).getProfile();

  Future<void> updateProfile({
    String? name,
    int? openingSavingsBalance,
    int? openingDailyBalance,
    String? avatarColor,
    bool? onboardingDone,
    bool? maskSavingsBalance,
    bool? maskDailyBalance,
  }) async {
    final current = state.valueOrNull ?? await ref.read(databaseProvider).getProfile();
    final updated = current.copyWith(
      name: name,
      openingSavingsBalance: openingSavingsBalance,
      openingDailyBalance: openingDailyBalance,
      avatarColor: avatarColor,
      onboardingDone: onboardingDone,
      maskSavingsBalance: maskSavingsBalance,
      maskDailyBalance: maskDailyBalance,
      updatedAt: DateTime.now().toIso8601String(),
    );
    await ref.read(databaseProvider).saveProfile(updated);
    state = AsyncData(updated);
  }
}

final profileProvider =
    AsyncNotifierProvider<ProfileNotifier, ProfileModel>(ProfileNotifier.new);

// --- Categories ---
class CategoriesNotifier extends AsyncNotifier<List<CategoryModel>> {
  @override
  Future<List<CategoryModel>> build() =>
      ref.read(databaseProvider).getCategories(includeArchived: true);

  Future<void> addCategory({
    required String name,
    required TransactionType type,
    required String iconKey,
    required String colorHex,
  }) async {
    final existing = state.valueOrNull ?? [];
    final maxOrder = existing
        .where((c) => c.type == type)
        .fold<int>(0, (m, c) => c.sortOrder > m ? c.sortOrder : m);
    final category = CategoryModel(
      id: 'cat-${_uuid.v4()}',
      name: name.trim(),
      type: type,
      iconKey: iconKey,
      colorHex: colorHex,
      isDefault: false,
      isArchived: false,
      sortOrder: maxOrder + 1,
      createdAt: DateTime.now().toIso8601String(),
    );
    await ref.read(databaseProvider).upsertCategory(category);
    ref.invalidateSelf();
  }

  Future<void> updateCategory(CategoryModel category) async {
    await ref.read(databaseProvider).upsertCategory(category);
    ref.invalidateSelf();
  }

  Future<bool> deleteOrArchive(String id) async {
    final archived = await ref.read(databaseProvider).deleteOrArchiveCategory(id);
    ref.invalidateSelf();
    return archived;
  }
}

final categoriesProvider =
    AsyncNotifierProvider<CategoriesNotifier, List<CategoryModel>>(
  CategoriesNotifier.new,
);

final categoryMapProvider = Provider<Map<String, CategoryModel>>((ref) {
  final list = ref.watch(categoriesProvider).valueOrNull ?? [];
  return {for (final c in list) c.id: c};
});

// --- Transactions ---
class TransactionsNotifier extends AsyncNotifier<List<TransactionModel>> {
  @override
  Future<List<TransactionModel>> build() =>
      ref.read(databaseProvider).getTransactions();

  Future<TransactionModel> addTransaction({
    required TransactionType type,
    required int amount,
    WalletType wallet = WalletType.daily,
    required String categoryId,
    required String date,
    String note = '',
  }) async {
    final now = DateTime.now().toIso8601String();
    final tx = TransactionModel(
      id: 'tx-${_uuid.v4()}',
      type: type,
      wallet: wallet,
      amount: amount,
      categoryId: categoryId,
      date: date,
      note: note.trim(),
      createdAt: now,
      updatedAt: now,
    );
    await ref.read(databaseProvider).upsertTransaction(tx);
    ref.invalidateSelf();
    return tx;
  }

  Future<void> updateTransaction(TransactionModel tx) async {
    final updated = tx.copyWith(updatedAt: DateTime.now().toIso8601String());
    await ref.read(databaseProvider).upsertTransaction(updated);
    ref.invalidateSelf();
  }

  Future<void> restoreTransaction(TransactionModel tx) async {
    await ref.read(databaseProvider).upsertTransaction(tx);
    ref.invalidateSelf();
  }

  Future<void> deleteTransaction(String id) async {
    await ref.read(databaseProvider).deleteTransaction(id);
    ref.invalidateSelf();
  }
}

final transactionsProvider =
    AsyncNotifierProvider<TransactionsNotifier, List<TransactionModel>>(
  TransactionsNotifier.new,
);

// --- Wishlists ---
class WishlistsNotifier extends AsyncNotifier<List<WishlistModel>> {
  @override
  Future<List<WishlistModel>> build() =>
      ref.read(databaseProvider).getWishlists();

  Future<void> addWishlist({
    required String title,
    required int targetAmount,
    int initialSaved = 0,
    WishlistPriority priority = WishlistPriority.medium,
    String? targetDate,
    String iconKey = 'star',
    String colorHex = '#280155',
    String note = '',
  }) async {
    if (initialSaved != 0) {
      throw ArgumentError('Setoran wishlist harus dilakukan dari Dana Simpan.');
    }
    final now = DateTime.now().toIso8601String();
    final achieved = initialSaved >= targetAmount;
    final item = WishlistModel(
      id: 'wl-${_uuid.v4()}',
      title: title.trim(),
      targetAmount: targetAmount,
      savedAmount: initialSaved,
      priority: priority,
      targetDate: targetDate,
      iconKey: iconKey,
      colorHex: colorHex,
      note: note.trim(),
      isAchieved: achieved,
      achievedAt: achieved ? now : null,
      createdAt: now,
      updatedAt: now,
    );
    await ref.read(databaseProvider).upsertWishlist(item);
    ref.invalidateSelf();
  }

  Future<void> updateWishlist(WishlistModel item) async {
    final now = DateTime.now().toIso8601String();
    await ref.read(databaseProvider).upsertWishlist(item.copyWith(updatedAt: now));
    ref.invalidateSelf();
  }

  Future<bool> adjustSavedAmount(WishlistModel item, int delta) async {
    final balance = ref.read(balanceSummaryProvider);
    if (delta > balance.savingsBalance || -delta > item.savedAmount) {
      return false;
    }
    final now = DateTime.now().toIso8601String();
    final next = item.savedAmount + delta;
    final achieved = next >= item.targetAmount;
    final updated = item.copyWith(
      savedAmount: next,
      isAchieved: achieved,
      achievedAt: achieved ? (item.achievedAt ?? now) : null,
      clearAchievedAt: !achieved,
      updatedAt: now,
    );
    await ref.read(databaseProvider).upsertWishlist(updated);
    ref.invalidateSelf();
    return true;
  }

  Future<void> toggleAchieved(WishlistModel item) async {
    final now = DateTime.now().toIso8601String();
    final nextAchieved = !item.isAchieved;
    final updated = item.copyWith(
      isAchieved: nextAchieved,
      achievedAt: nextAchieved ? now : null,
      clearAchievedAt: !nextAchieved,
      updatedAt: now,
    );
    await ref.read(databaseProvider).upsertWishlist(updated);
    ref.invalidateSelf();
  }

  Future<void> deleteWishlist(String id) async {
    await ref.read(databaseProvider).deleteWishlist(id);
    ref.invalidateSelf();
  }
}

final wishlistsProvider =
    AsyncNotifierProvider<WishlistsNotifier, List<WishlistModel>>(
  WishlistsNotifier.new,
);

// --- Protected Funds (Dana Minimal Tabungan) ---
class ProtectedFundsNotifier extends AsyncNotifier<List<ProtectedFundModel>> {
  @override
  Future<List<ProtectedFundModel>> build() =>
      ref.read(databaseProvider).getProtectedFunds();

  Future<void> addFund({
    required String name,
    required int minAmount,
    String colorHex = '#280155',
    String iconKey = 'shield',
    String note = '',
  }) async {
    final now = DateTime.now().toIso8601String();
    final item = ProtectedFundModel(
      id: 'pf-${_uuid.v4()}',
      name: name.trim(),
      minAmount: minAmount,
      colorHex: colorHex,
      iconKey: iconKey,
      note: note.trim(),
      isActive: true,
      createdAt: now,
      updatedAt: now,
    );
    await ref.read(databaseProvider).upsertProtectedFund(item);
    ref.invalidateSelf();
  }

  Future<void> updateFund(ProtectedFundModel item) async {
    final updated = item.copyWith(updatedAt: DateTime.now().toIso8601String());
    await ref.read(databaseProvider).upsertProtectedFund(updated);
    ref.invalidateSelf();
  }

  Future<void> deleteFund(String id) async {
    await ref.read(databaseProvider).deleteProtectedFund(id);
    ref.invalidateSelf();
  }
}

final protectedFundsProvider =
    AsyncNotifierProvider<ProtectedFundsNotifier, List<ProtectedFundModel>>(
  ProtectedFundsNotifier.new,
);

// --- Derived Balance Summary ---
final balanceSummaryProvider = Provider<BalanceSummary>((ref) {
  final profile = ref.watch(profileProvider).valueOrNull;
  final transactions = ref.watch(transactionsProvider).valueOrNull ?? [];
  final wishlists = ref.watch(wishlistsProvider).valueOrNull ?? [];
  return computeBalanceSummary(
    openingSavingsBalance: profile?.openingSavingsBalance ?? 0,
    openingDailyBalance: profile?.openingDailyBalance ?? 0,
    transactions: transactions,
    wishlists: wishlists,
  );
});

// --- Reports Filter State ---
final reportTimeRangeProvider =
    StateProvider<TimeRangeOption>((ref) => TimeRangeOption.thisMonth);

final reportCustomRangeProvider = StateProvider<DateRangeValue?>((ref) => null);

final analyticsProvider = Provider<AnalyticsData>((ref) {
  final option = ref.watch(reportTimeRangeProvider);
  final custom = ref.watch(reportCustomRangeProvider);
  final range = DateRangeValue.forOption(option, custom: custom);
  final transactions = ref.watch(transactionsProvider).valueOrNull ?? [];
  return buildAnalytics(allTransactions: transactions, range: range);
});

// --- Quick Amounts (Nominal Cepat) ---
class QuickAmountsNotifier extends AsyncNotifier<List<QuickAmountModel>> {
  @override
  Future<List<QuickAmountModel>> build() =>
      ref.read(databaseProvider).getQuickAmounts();

  Future<bool> addAmount(int amount) async {
    final existing = state.valueOrNull ?? [];
    if (amount <= 0 || existing.any((e) => e.amount == amount)) {
      return false;
    }
    final maxOrder = existing.fold<int>(
      0,
      (m, e) => e.sortOrder > m ? e.sortOrder : m,
    );
    final item = QuickAmountModel(
      id: 'qa-${_uuid.v4()}',
      amount: amount,
      sortOrder: maxOrder + 1,
      createdAt: DateTime.now().toIso8601String(),
    );
    await ref.read(databaseProvider).upsertQuickAmount(item);
    ref.invalidateSelf();
    return true;
  }

  Future<bool> updateAmount(QuickAmountModel item, int newAmount) async {
    final existing = state.valueOrNull ?? [];
    if (newAmount <= 0 ||
        existing.any((e) => e.id != item.id && e.amount == newAmount)) {
      return false;
    }
    await ref
        .read(databaseProvider)
        .upsertQuickAmount(item.copyWith(amount: newAmount));
    ref.invalidateSelf();
    return true;
  }

  Future<void> deleteAmount(String id) async {
    await ref.read(databaseProvider).deleteQuickAmount(id);
    ref.invalidateSelf();
  }

  Future<void> resetToDefault() async {
    await ref.read(databaseProvider).resetQuickAmountsToDefault();
    ref.invalidateSelf();
  }
}

final quickAmountsProvider =
    AsyncNotifierProvider<QuickAmountsNotifier, List<QuickAmountModel>>(
  QuickAmountsNotifier.new,
);

// --- Helper Reset Semua Data ---
Future<void> resetAllAppData(WidgetRef ref) async {
  await ref.read(databaseProvider).resetAllData();
  ref.invalidate(profileProvider);
  ref.invalidate(categoriesProvider);
  ref.invalidate(transactionsProvider);
  ref.invalidate(wishlistsProvider);
  ref.invalidate(protectedFundsProvider);
  ref.invalidate(quickAmountsProvider);
}

Future<void> importAppData(
  WidgetRef ref,
  Map<String, dynamic> backup,
) async {
  await ref.read(databaseProvider).importAllData(backup);
  ref.invalidate(profileProvider);
  ref.invalidate(categoriesProvider);
  ref.invalidate(transactionsProvider);
  ref.invalidate(wishlistsProvider);
  ref.invalidate(protectedFundsProvider);
  ref.invalidate(quickAmountsProvider);
}
