import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/enums.dart';
import '../../core/icons.dart';
import '../../core/money.dart';
import '../../core/theme.dart';
import '../../core/transaction_logic.dart';
import '../../models/category_model.dart';
import '../../providers/app_providers.dart';
import 'transaction_detail_screen.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final _searchCtrl = TextEditingController();
  TransactionType? _typeFilter;
  String? _categoryFilter;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _clearFilters() {
    setState(() {
      _typeFilter = null;
      _categoryFilter = null;
      _searchCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final allTx = ref.watch(transactionsProvider).valueOrNull ?? [];
    final categories = ref.watch(categoriesProvider).valueOrNull ?? [];
    final categoryMap = {for (final c in categories) c.id: c};
    final categoryNames = {for (final c in categories) c.id: c.name};

    final filtered = filterTransactions(
      transactions: allTx,
      type: _typeFilter,
      categoryId: _categoryFilter,
      query: _searchCtrl.text,
      categoryNames: categoryNames,
    );
    final grouped = groupTransactionsByDay(filtered);
    final hasFilter =
        _typeFilter != null ||
        _categoryFilter != null ||
        _searchCtrl.text.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat'),
        actions: [
          if (hasFilter)
            TextButton(onPressed: _clearFilters, child: const Text('Reset')),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Cari kategori atau catatan',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() {});
                        },
                      )
                    : null,
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              children: [
                ChoiceChip(
                  label: const Text('Semua'),
                  selected: _typeFilter == null,
                  onSelected: (_) => setState(() => _typeFilter = null),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Pengeluaran'),
                  selected: _typeFilter == TransactionType.expense,
                  onSelected: (_) => setState(() {
                    _typeFilter = TransactionType.expense;
                    _categoryFilter = null;
                  }),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Pemasukan'),
                  selected: _typeFilter == TransactionType.income,
                  onSelected: (_) => setState(() {
                    _typeFilter = TransactionType.income;
                    _categoryFilter = null;
                  }),
                ),
                const SizedBox(width: 8),
                ActionChip(
                  avatar: const Icon(Icons.tune_rounded, size: 16),
                  label: Text(
                    _categoryFilter == null
                        ? 'Semua kategori'
                        : (categoryMap[_categoryFilter]?.name ?? 'Kategori'),
                  ),
                  onPressed: () => _pickCategory(categories),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        hasFilter
                            ? 'Tidak ada transaksi yang cocok dengan filter.'
                            : 'Belum ada transaksi. Ketuk tombol + untuk mencatat.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: MoneyLogColors.textSecondary,
                        ),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                    itemCount: grouped.length,
                    itemBuilder: (context, idx) {
                      final entry = grouped.entries.elementAt(idx);
                      final date = Money.parseIsoDate(entry.key);
                      final items = entry.value;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
                            child: Text(
                              Money.formatTanggal(date),
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: MoneyLogColors.textSecondary,
                              ),
                            ),
                          ),
                          Card(
                            child: Column(
                              children: [
                                for (var i = 0; i < items.length; i++) ...[
                                  Builder(
                                    builder: (context) {
                                      final tx = items[i];
                                      final cat = categoryMap[tx.categoryId];
                                      final isIncome =
                                          tx.type == TransactionType.income;
                                      const color = MoneyLogColors.primary;
                                      return ListTile(
                                        onTap: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  TransactionDetailScreen(
                                                    transactionId: tx.id,
                                                  ),
                                            ),
                                          );
                                        },
                                        leading: Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: MoneyLogColors.alpha(
                                              color,
                                              0.14,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: Icon(
                                            MoneyLogIcons.fromKey(
                                              cat?.iconKey ?? 'more',
                                            ),
                                            color: color,
                                            size: 20,
                                          ),
                                        ),
                                        title: Text(
                                          cat?.name ?? 'Kategori lama',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                          ),
                                        ),
                                        subtitle:
                                            (tx.note.isNotEmpty ||
                                                tx.wallet == WalletType.savings)
                                            ? Text(
                                                [
                                                  if (tx.wallet ==
                                                      WalletType.savings)
                                                    'Dana Simpan',
                                                  if (tx.note.isNotEmpty)
                                                    tx.note,
                                                ].join(' • '),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: MoneyLogColors
                                                      .textSecondary,
                                                ),
                                              )
                                            : null,
                                        trailing: Text(
                                          Money.formatSigned(
                                            tx.amount,
                                            isIncome: isIncome,
                                          ),
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13.5,
                                            color: isIncome
                                                ? MoneyLogColors.income
                                                : MoneyLogColors.expense,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                  if (i != items.length - 1)
                                    const Divider(indent: 64),
                                ],
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickCategory(List<CategoryModel> categories) async {
    final options = categories
        .where((c) => _typeFilter == null || c.type == _typeFilter)
        .toList();

    final picked = await showModalBottomSheet<String?>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              leading: const Icon(Icons.all_inclusive_rounded),
              title: const Text('Semua kategori'),
              onTap: () => Navigator.pop(context, ''),
            ),
            for (final cat in options)
              ListTile(
                leading: Icon(
                  MoneyLogIcons.fromKey(cat.iconKey),
                  color: MoneyLogColors.primary,
                ),
                title: Text(cat.name),
                subtitle: Text(cat.type.label),
                onTap: () => Navigator.pop(context, cat.id),
              ),
          ],
        ),
      ),
    );

    if (picked == null) return;
    setState(() => _categoryFilter = picked.isEmpty ? null : picked);
  }
}
