import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/enums.dart';
import '../../core/icons.dart';
import '../../core/money.dart';
import '../../core/theme.dart';
import '../../core/transaction_logic.dart';
import '../../models/category_model.dart';
import '../../models/transaction_model.dart';
import '../../models/wishlist_model.dart';
import '../../providers/app_providers.dart';
import '../profile/protected_funds_screen.dart';
import '../transactions/transaction_detail_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, required this.onNavigateTab});

  final ValueChanged<int> onNavigateTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).valueOrNull;
    final balance = ref.watch(balanceSummaryProvider);
    final transactions = ref.watch(transactionsProvider).valueOrNull ?? [];
    final categoryMap = ref.watch(categoryMapProvider);
    final wishlists = (ref.watch(wishlistsProvider).valueOrNull ?? [])
        .where((w) => !w.isAchieved)
        .toList();
    final protectedFunds = (ref.watch(protectedFundsProvider).valueOrNull ?? [])
        .where((f) => f.isActive)
        .toList();

    final thisMonth = DateRangeValue.forOption(TimeRangeOption.thisMonth);
    final monthTx = filterTransactions(
      transactions: transactions,
      range: thisMonth,
    );
    var monthIncome = 0;
    var monthExpense = 0;
    for (final tx in monthTx) {
      if (tx.type == TransactionType.income) {
        monthIncome += tx.amount;
      } else {
        monthExpense += tx.amount;
      }
    }

    final recentTx = transactions.take(5).toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Halo, ${profile?.name ?? 'Saya'}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            Text(
              Money.formatBulanTahun(DateTime.now()),
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: MoneyLogColors.textSecondary,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Dana Minimal Tabungan',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProtectedFundsScreen()),
              );
            },
            icon: const Icon(
              Icons.shield_outlined,
              color: MoneyLogColors.primary,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(transactionsProvider);
          ref.invalidate(wishlistsProvider);
          ref.invalidate(protectedFundsProvider);
          ref.invalidate(profileProvider);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            _BalanceHeroCard(
              balance: balance,
              monthIncome: monthIncome,
              monthExpense: monthExpense,
            ),
            const SizedBox(height: 14),
            _ProtectedMapCard(
              totalBalance: balance.totalBalance,
              totalProtected: balance.totalProtected,
              totalWishlist: balance.totalWishlistAllocated,
              fundCount: protectedFunds.length,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const ProtectedFundsScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            _SectionHeader(
              title: 'Wishlist Impian',
              actionLabel: 'Lihat semua',
              onAction: () => onNavigateTab(2),
            ),
            const SizedBox(height: 10),
            if (wishlists.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: MoneyLogColors.primarySoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.star_outline_rounded,
                          color: MoneyLogColors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Belum ada wishlist',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Tambahkan barang atau impian untuk memotivasi tabunganmu.',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: MoneyLogColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              SizedBox(
                height: 132,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: wishlists.take(5).length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, idx) {
                    return _WishlistMiniCard(
                      item: wishlists[idx],
                      onTap: () => onNavigateTab(2),
                    );
                  },
                ),
              ),
            const SizedBox(height: 22),
            _SectionHeader(
              title: 'Transaksi terakhir',
              actionLabel: 'Riwayat',
              onAction: () => onNavigateTab(1),
            ),
            const SizedBox(height: 10),
            if (recentTx.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'Belum ada transaksi. Ketuk tombol + di kanan bawah untuk mulai mencatat.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: MoneyLogColors.textSecondary,
                      fontSize: 13.5,
                    ),
                  ),
                ),
              )
            else
              Card(
                child: Column(
                  children: [
                    for (var i = 0; i < recentTx.length; i++) ...[
                      _RecentTxTile(
                        tx: recentTx[i],
                        category: categoryMap[recentTx[i].categoryId],
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => TransactionDetailScreen(
                                transactionId: recentTx[i].id,
                              ),
                            ),
                          );
                        },
                      ),
                      if (i != recentTx.length - 1) const Divider(indent: 64),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BalanceHeroCard extends StatelessWidget {
  const _BalanceHeroCard({
    required this.balance,
    required this.monthIncome,
    required this.monthExpense,
  });

  final BalanceSummary balance;
  final int monthIncome;
  final int monthExpense;

  @override
  Widget build(BuildContext context) {
    final isWarning = balance.isDippingIntoProtected;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [MoneyLogColors.primary, MoneyLogColors.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Saldo aman dibelanjakan',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            Money.format(balance.safeToSpend),
            style: TextStyle(
              color: isWarning ? const Color(0xFFFFD580) : Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Total saldo: ${Money.format(balance.totalBalance)}',
            style: const TextStyle(color: Colors.white70, fontSize: 12.5),
          ),
          if (isWarning) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: MoneyLogColors.alpha(Colors.amber, 0.22),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.warning_amber_rounded, color: Colors.amber, size: 16),
                  SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Saldo menyentuh dana minimal tabungan / wishlist.',
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _FlowPill(
                  icon: Icons.arrow_downward_rounded,
                  iconColor: const Color(0xFF81E6B0),
                  label: 'Masuk bulan ini',
                  amount: Money.formatCompact(monthIncome),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _FlowPill(
                  icon: Icons.arrow_upward_rounded,
                  iconColor: const Color(0xFFFFA39E),
                  label: 'Keluar bulan ini',
                  amount: Money.formatCompact(monthExpense),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FlowPill extends StatelessWidget {
  const _FlowPill({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.amount,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String amount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: MoneyLogColors.alpha(Colors.white, 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                ),
                Text(
                  amount,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProtectedMapCard extends StatelessWidget {
  const _ProtectedMapCard({
    required this.totalBalance,
    required this.totalProtected,
    required this.totalWishlist,
    required this.fundCount,
    required this.onTap,
  });

  final int totalBalance;
  final int totalProtected;
  final int totalWishlist;
  final int fundCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final safeTotal = totalBalance <= 0 ? 1 : totalBalance;
    final pRatio = (totalProtected / safeTotal).clamp(0.0, 1.0);
    final wRatio = (totalWishlist / safeTotal).clamp(0.0, (1.0 - pRatio));

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: MoneyLogColors.primarySoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.shield_rounded,
                      color: MoneyLogColors.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Pemetaan Dana Minimal',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14.5,
                          ),
                        ),
                        Text(
                          fundCount == 0
                              ? 'Belum ada pos terkunci — ketuk untuk atur'
                              : '$fundCount pos tabungan tidak boleh dibelanjakan',
                          style: const TextStyle(
                            fontSize: 12,
                            color: MoneyLogColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: MoneyLogColors.textMuted,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  height: 10,
                  child: Row(
                    children: [
                      if (pRatio > 0)
                        Flexible(
                          flex: (pRatio * 1000).round().clamp(1, 1000),
                          child: Container(color: MoneyLogColors.primary),
                        ),
                      if (wRatio > 0)
                        Flexible(
                          flex: (wRatio * 1000).round().clamp(1, 1000),
                          child: Container(color: const Color(0xFF9C6ADE)),
                        ),
                      Flexible(
                        flex: ((1.0 - pRatio - wRatio) * 1000)
                            .round()
                            .clamp(1, 1000),
                        child: Container(color: MoneyLogColors.incomeSoft),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _LegendDot(
                    color: MoneyLogColors.primary,
                    label: 'Terkunci: ${Money.formatCompact(totalProtected)}',
                  ),
                  _LegendDot(
                    color: const Color(0xFF9C6ADE),
                    label: 'Wishlist: ${Money.formatCompact(totalWishlist)}',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: MoneyLogColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: MoneyLogColors.textPrimary,
            ),
          ),
        ),
        TextButton(
          onPressed: onAction,
          child: Text(actionLabel),
        ),
      ],
    );
  }
}

class _WishlistMiniCard extends StatelessWidget {
  const _WishlistMiniCard({required this.item, required this.onTap});

  final WishlistModel item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = MoneyLogColors.fromHex(item.colorHex);
    final pct = (item.progress * 100).round();

    return SizedBox(
      width: 210,
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: MoneyLogColors.alpha(color, 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        MoneyLogIcons.fromKey(item.iconKey),
                        color: color,
                        size: 18,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '$pct%',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${Money.formatCompact(item.savedAmount)} / ${Money.formatCompact(item.targetAmount)}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: MoneyLogColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: item.progress,
                    minHeight: 6,
                    backgroundColor: MoneyLogColors.primarySoft,
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RecentTxTile extends StatelessWidget {
  const _RecentTxTile({
    required this.tx,
    required this.category,
    required this.onTap,
  });

  final TransactionModel tx;
  final CategoryModel? category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isIncome = tx.type == TransactionType.income;
    final catColor = MoneyLogColors.fromHex(
      category?.colorHex ?? (isIncome ? '#2E7D5B' : '#280155'),
    );

    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: MoneyLogColors.alpha(catColor, 0.14),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          MoneyLogIcons.fromKey(category?.iconKey ?? 'more'),
          color: catColor,
          size: 21,
        ),
      ),
      title: Text(
        category?.name ?? 'Kategori lama',
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      subtitle: Text(
        tx.note.isNotEmpty
            ? '${Money.formatTanggalSingkat(Money.parseIsoDate(tx.date))} • ${tx.note}'
            : Money.formatTanggalSingkat(Money.parseIsoDate(tx.date)),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 12,
          color: MoneyLogColors.textSecondary,
        ),
      ),
      trailing: Text(
        Money.formatSigned(tx.amount, isIncome: isIncome),
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 13.5,
          color: isIncome ? MoneyLogColors.income : MoneyLogColors.expense,
        ),
      ),
    );
  }
}
