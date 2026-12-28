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
import '../profile/balance_adjustment_screen.dart';
import '../transactions/transaction_detail_screen.dart';
import 'calculator_screen.dart';
import '../wishlist/wishlist_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({
    super.key,
    required this.onNavigateTab,
    this.scrollController,
  });

  final ValueChanged<int> onNavigateTab;
  final ScrollController? scrollController;

  void _openWishlist(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const WishlistScreen()));
  }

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
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(transactionsProvider);
          ref.invalidate(wishlistsProvider);
          ref.invalidate(profileProvider);
        },
        child: ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            _BalanceHeroCard(
              balance: balance,
              hideDompet: profile?.hideDompetHarian ?? true,
              hideDana: profile?.hideDanaSimpan ?? true,
              monthIncome: monthIncome,
              monthExpense: monthExpense,
              onToggleDompet: () =>
                  ref.read(profileProvider.notifier).updateProfile(
                        hideDompetHarian: !(profile?.hideDompetHarian ?? true),
                      ),
              onToggleDana: () =>
                  ref.read(profileProvider.notifier).updateProfile(
                        hideDanaSimpan: !(profile?.hideDanaSimpan ?? true),
                      ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _SubmenuCard(
                    icon: Icons.calculate_rounded,
                    label: 'Kalkulator',
                    subtitle: 'Hitung & salin hasil',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const CalculatorScreen(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SubmenuCard(
                    icon: Icons.tune_rounded,
                    label: 'Atur saldo',
                    subtitle: 'Sesuaikan isi kantong',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const BalanceAdjustmentScreen(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _SectionHeader(
              title: 'Wishlist',
              actionLabel: 'Lihat semua',
              onAction: () => _openWishlist(context),
            ),
            const SizedBox(height: 10),
            if (wishlists.isEmpty)
              Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => _openWishlist(context),
                  child: const Padding(
                    padding: EdgeInsets.all(16),
                    child: Row(
                      children: [
                        _PurpleIconBox(iconKey: 'star'),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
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
                        Icon(
                          Icons.chevron_right_rounded,
                          color: MoneyLogColors.textMuted,
                        ),
                      ],
                    ),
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
                      onTap: () => _openWishlist(context),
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
                    'Belum ada transaksi. Ketuk tombol + di tengah bawah untuk mulai mencatat.',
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

class _SubmenuCard extends StatelessWidget {
  const _SubmenuCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: MoneyLogColors.primarySoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: MoneyLogColors.primary, size: 21),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: MoneyLogColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PurpleIconBox extends StatelessWidget {
  const _PurpleIconBox({required this.iconKey, this.size = 42});

  final String iconKey;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: MoneyLogColors.primarySoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: MoneyLogIcons.widget(
          iconKey,
          color: MoneyLogColors.primary,
          size: size * 0.5,
        ),
      ),
    );
  }
}

/// Kartu saldo: Dompet Harian sebagai angka utama, Dana Simpan di
/// bawahnya, lalu Total saldo. Keduanya bisa disamarkan (mata).
class _BalanceHeroCard extends StatelessWidget {
  const _BalanceHeroCard({
    required this.balance,
    required this.hideDompet,
    required this.hideDana,
    required this.monthIncome,
    required this.monthExpense,
    required this.onToggleDompet,
    required this.onToggleDana,
  });

  final BalanceSummary balance;
  final bool hideDompet;
  final bool hideDana;
  final int monthIncome;
  final int monthExpense;
  final VoidCallback onToggleDompet;
  final VoidCallback onToggleDana;

  @override
  Widget build(BuildContext context) {
    final hideTotal = hideDompet || hideDana;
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
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              _EyeButton(hidden: hideDompet, onTap: onToggleDompet),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            Money.formatMasked(balance.dompetHarian, hidden: hideDompet),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: MoneyLogColors.alpha(Colors.white, 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const ChickenBankIcon(color: Colors.white70, size: 18),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Dana Simpan',
                        style: TextStyle(color: Colors.white70, fontSize: 12.5),
                      ),
                    ),
                    Text(
                      Money.formatMasked(balance.danaSimpan, hidden: hideDana),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    _EyeButton(hidden: hideDana, onTap: onToggleDana),
                  ],
                ),
                const SizedBox(height: 8),
                const Divider(color: Colors.white24, height: 1),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Total saldo',
                        style: TextStyle(color: Colors.white70, fontSize: 12.5),
                      ),
                    ),
                    Text(
                      Money.formatMasked(
                        balance.totalBalance,
                        hidden: hideTotal,
                      ),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(width: 34),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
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

class _EyeButton extends StatelessWidget {
  const _EyeButton({required this.hidden, required this.onTap});

  final bool hidden;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: hidden ? 'Tampilkan saldo' : 'Samarkan saldo',
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 34, minHeight: 30),
      onPressed: onTap,
      icon: Icon(
        hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        color: Colors.white70,
        size: 20,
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
        TextButton(onPressed: onAction, child: Text(actionLabel)),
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
                    _PurpleIconBox(
                      iconKey: item.iconKey,
                      size: 34,
                    ),
                    const Spacer(),
                    Text(
                      '$pct%',
                      style: const TextStyle(
                        color: MoneyLogColors.primary,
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
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      MoneyLogColors.primary,
                    ),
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
    final subtitle = [
      Money.formatTanggalSingkat(Money.parseIsoDate(tx.date)),
      if (tx.wallet == WalletType.savings) 'Dana Simpan',
      if (tx.note.isNotEmpty) tx.note,
    ].join(' • ');
    return ListTile(
      onTap: onTap,
      leading: _PurpleIconBox(
        iconKey: category?.iconKey ?? 'more',
      ),
      title: Text(
        category?.name ?? 'Kategori lama',
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      subtitle: Text(
        subtitle,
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
