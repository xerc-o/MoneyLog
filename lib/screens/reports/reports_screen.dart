import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/csv_export.dart';
import '../../core/enums.dart';
import '../../core/icons.dart';
import '../../core/money.dart';
import '../../core/theme.dart';
import '../../core/transaction_logic.dart';
import '../../models/category_model.dart';
import '../../providers/app_providers.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key, this.scrollController});

  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final option = ref.watch(reportTimeRangeProvider);
    final analytics = ref.watch(analyticsProvider);
    final categoryMap = ref.watch(categoryMapProvider);
    final allTx = ref.watch(transactionsProvider).valueOrNull ?? [];

    final diffExp = analytics.totalExpense - analytics.prevExpense;
    final diffInc = analytics.totalIncome - analytics.prevIncome;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan'),
        actions: [
          IconButton(
            tooltip: 'Ekspor CSV',
            icon: const Icon(Icons.download_rounded),
            onPressed: allTx.isEmpty
                ? null
                : () async {
                    try {
                      final fileName = await exportAndShareTransactionsCsv(
                        transactions: allTx,
                        categoryMap: categoryMap,
                      );
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '${allTx.length} transaksi diekspor ke $fileName',
                          ),
                        ),
                      );
                    } catch (e) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Gagal ekspor CSV: $e')),
                      );
                    }
                  },
          ),
        ],
      ),
      body: ListView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
        children: [
          Wrap(
            spacing: 8,
            children: TimeRangeOption.values.map((opt) {
              return ChoiceChip(
                label: Text(opt.label),
                selected: option == opt,
                onSelected: (_) async {
                  if (opt == TimeRangeOption.custom) {
                    final picked = await showDateRangePicker(
                      context: context,
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                      initialDateRange: DateTimeRange(
                        start: analytics.range.start,
                        end: analytics.range.end,
                      ),
                    );
                    if (picked != null) {
                      ref.read(reportCustomRangeProvider.notifier).state =
                          DateRangeValue(start: picked.start, end: picked.end);
                      ref.read(reportTimeRangeProvider.notifier).state = opt;
                    }
                  } else {
                    ref.read(reportTimeRangeProvider.notifier).state = opt;
                  }
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 6),
          Text(
            '${Money.formatTanggalSingkat(analytics.range.start)} – ${Money.formatTanggalSingkat(analytics.range.end)}',
            style: const TextStyle(
              fontSize: 12.5,
              color: MoneyLogColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _MetricCard(
                  title: 'Pemasukan',
                  value: Money.format(analytics.totalIncome),
                  color: MoneyLogColors.income,
                  delta: _deltaText(diffInc, analytics.prevIncome),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricCard(
                  title: 'Pengeluaran',
                  value: Money.format(analytics.totalExpense),
                  color: MoneyLogColors.expense,
                  delta: _deltaText(diffExp, analytics.prevExpense),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _KeyStatRow(
                    label: 'Selisih bersih periode ini',
                    value: Money.format(analytics.netCashflow),
                    valueColor: analytics.netCashflow >= 0
                        ? MoneyLogColors.income
                        : MoneyLogColors.expense,
                  ),
                  const Divider(height: 20),
                  _KeyStatRow(
                    label: 'Persentase tabungan',
                    value: '${analytics.savingsRate.toStringAsFixed(1)}%',
                  ),
                  const Divider(height: 20),
                  _KeyStatRow(
                    label: 'Rata-rata pengeluaran / hari',
                    value: Money.format(analytics.avgDailyExpense),
                  ),
                  if (analytics.largestExpense != null) ...[
                    const Divider(height: 20),
                    _KeyStatRow(
                      label: 'Pengeluaran terbesar',
                      value: Money.format(analytics.largestExpense!.amount),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Pengeluaran per kategori',
            style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          _CategoryBreakdownCard(
            items: analytics.expenseByCategory,
            grandTotal: analytics.totalExpense,
            categoryMap: categoryMap,
            emptyText: 'Belum ada pengeluaran pada periode ini.',
          ),
          const SizedBox(height: 20),
          const Text(
            'Pemasukan per kategori',
            style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          _CategoryBreakdownCard(
            items: analytics.incomeByCategory,
            grandTotal: analytics.totalIncome,
            categoryMap: categoryMap,
            emptyText: 'Belum ada pemasukan pada periode ini.',
          ),
          if (analytics.monthlySummaries.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Text(
              'Ringkasan per bulan',
              style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Card(
              child: Column(
                children: [
                  for (var i = 0;
                      i < analytics.monthlySummaries.length;
                      i++) ...[
                    Builder(
                      builder: (context) {
                        final m = analytics.monthlySummaries[i];
                        return ListTile(
                          title: Text(
                            m.label,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            'Masuk ${Money.formatCompact(m.income)} • Keluar ${Money.formatCompact(m.expense)}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: MoneyLogColors.textSecondary,
                            ),
                          ),
                          trailing: Text(
                            Money.format(m.net),
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: m.net >= 0
                                  ? MoneyLogColors.income
                                  : MoneyLogColors.expense,
                            ),
                          ),
                        );
                      },
                    ),
                    if (i != analytics.monthlySummaries.length - 1)
                      const Divider(),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _deltaText(int diff, int prev) {
    if (prev == 0) return 'vs periode lalu';
    final pct = ((diff / prev) * 100).round();
    final sign = pct >= 0 ? '+' : '';
    return '$sign$pct% vs lalu';
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.color,
    required this.delta,
  });

  final String title;
  final String value;
  final Color color;
  final String delta;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: MoneyLogColors.textSecondary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              delta,
              style: const TextStyle(
                fontSize: 11,
                color: MoneyLogColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KeyStatRow extends StatelessWidget {
  const _KeyStatRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: MoneyLogColors.textSecondary,
              fontSize: 13.5,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14,
            color: valueColor ?? MoneyLogColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _CategoryBreakdownCard extends StatelessWidget {
  const _CategoryBreakdownCard({
    required this.items,
    required this.grandTotal,
    required this.categoryMap,
    required this.emptyText,
  });

  final List<CategoryTotal> items;
  final int grandTotal;
  final Map<String, CategoryModel> categoryMap;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Text(
            emptyText,
            style: const TextStyle(
              color: MoneyLogColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            for (var i = 0; i < items.length; i++) ...[
              Builder(
                builder: (context) {
                  final item = items[i];
                  final cat = categoryMap[item.categoryId];
                  const color = MoneyLogColors.primary;
                  final ratio =
                      grandTotal <= 0 ? 0.0 : (item.total / grandTotal);
                  final pct = (ratio * 100).round();

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            MoneyLogIcons.widget(
                              cat?.iconKey ?? 'more',
                              color: color,
                              size: 19,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                cat?.name ?? 'Kategori lama',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13.5,
                                ),
                              ),
                            ),
                            Text(
                              '${Money.format(item.total)} ($pct%)',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: ratio.clamp(0.0, 1.0),
                            minHeight: 7,
                            backgroundColor: MoneyLogColors.primarySoft,
                            valueColor: AlwaysStoppedAnimation<Color>(color),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
