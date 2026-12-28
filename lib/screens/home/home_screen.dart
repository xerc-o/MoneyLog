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
import '../transactions/transaction_detail_screen.dart';
import '../wishlist/wishlist_screen.dart';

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
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            ),
            Text(
              Money.formatBulanTahun(DateTime.now()),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: MoneyLogColors.textSecondary,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Profil',
            onPressed: () {
              onNavigateTab(3);
            },
            icon: const Icon(
              Icons.person_outline_rounded,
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
              maskBalance: profile?.maskDailyBalance ?? true,
              maskTotal: (profile?.maskDailyBalance ?? true) ||
                  (profile?.maskSavingsBalance ?? true),
              onToggleMask: () => ref
                  .read(profileProvider.notifier)
                  .updateProfile(maskDailyBalance: !(profile?.maskDailyBalance ?? true)),
              monthIncome: monthIncome,
              monthExpense: monthExpense,
            ),
            const SizedBox(height: 14),
            _WalletBreakdownCard(
              balance: balance,
              maskSavings: profile?.maskSavingsBalance ?? true,
              maskDaily: profile?.maskDailyBalance ?? true,
              onToggleSavingsMask: () => ref
                  .read(profileProvider.notifier)
                  .updateProfile(maskSavingsBalance: !(profile?.maskSavingsBalance ?? true)),
              onToggleDailyMask: () => ref
                  .read(profileProvider.notifier)
                  .updateProfile(maskDailyBalance: !(profile?.maskDailyBalance ?? true)),
            ),
            const SizedBox(height: 20),
            _SectionHeader(
              title: 'Wishlist Impian',
              actionLabel: 'Lihat semua',
              onAction: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const WishlistScreen()),
              ),
            ),
            const SizedBox(height: 10),
            if (wishlists.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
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
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const WishlistScreen(),
                        ),
                      ),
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
                      fontSize: 14.5,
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
    required this.maskBalance,
    required this.maskTotal,
    required this.onToggleMask,
    required this.monthIncome,
    required this.monthExpense,
  });

  final BalanceSummary balance;
  final bool maskBalance;
  final bool maskTotal;
  final VoidCallback onToggleMask;
  final int monthIncome;
  final int monthExpense;

  @override
  Widget build(BuildContext context) {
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
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Dompet Harian',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: maskBalance ? 'Tampilkan saldo' : 'Samarkan saldo',
                onPressed: onToggleMask,
                icon: Icon(
                  maskBalance ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  color: Colors.white,
                  size: 23,
                ),
              ),
            ],
          ),
          Text(
            maskBalance ? '••••••' : Money.format(balance.dailyBalance),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Total saldo: ${maskTotal ? '••••••' : Money.format(balance.totalBalance)}',
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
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

class _WalletBreakdownCard extends StatelessWidget {
  const _WalletBreakdownCard({
    required this.balance,
    required this.maskSavings,
    required this.maskDaily,
    required this.onToggleSavingsMask,
    required this.onToggleDailyMask,
  });

  final BalanceSummary balance;
  final bool maskSavings;
  final bool maskDaily;
  final VoidCallback onToggleSavingsMask;
  final VoidCallback onToggleDailyMask;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _WalletBalanceTile(
            label: 'Dana Simpan',
            amount: balance.savingsBalance,
            hidden: maskSavings,
            icon: Icons.savings_rounded,
            onToggle: onToggleSavingsMask,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _WalletBalanceTile(
            label: 'Dompet Harian',
            amount: balance.dailyBalance,
            hidden: maskDaily,
            icon: Icons.account_balance_wallet_rounded,
            onToggle: onToggleDailyMask,
          ),
        ),
      ],
    );
  }
}

class _WalletBalanceTile extends StatelessWidget {
  const _WalletBalanceTile({
    required this.label,
    required this.amount,
    required this.hidden,
    required this.icon,
    required this.onToggle,
  });

  final String label;
  final int amount;
  final bool hidden;
  final IconData icon;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 4, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: MoneyLogColors.primary, size: 22),
                const Spacer(),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: hidden ? 'Tampilkan saldo' : 'Samarkan saldo',
                  onPressed: onToggle,
                  icon: Icon(
                    hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    size: 20,
                  ),
                ),
              ],
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: MoneyLogColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              hidden ? '••••••' : Money.format(amount),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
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
    const catColor = MoneyLogColors.primary;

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
          size: 24,
        ),
      ),
      title: Text(
        category?.name ?? 'Kategori lama',
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15.5),
      ),
      subtitle: Text(
        tx.note.isNotEmpty
            ? '${tx.wallet.label} • ${Money.formatTanggalSingkat(Money.parseIsoDate(tx.date))} • ${tx.note}'
            : '${tx.wallet.label} • ${Money.formatTanggalSingkat(Money.parseIsoDate(tx.date))}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 13,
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
