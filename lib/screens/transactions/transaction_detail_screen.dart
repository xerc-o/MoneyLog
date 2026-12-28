import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/enums.dart';
import '../../core/icons.dart';
import '../../core/money.dart';
import '../../core/theme.dart';
import '../../providers/app_providers.dart';
import 'add_transaction_screen.dart';

class TransactionDetailScreen extends ConsumerWidget {
  const TransactionDetailScreen({super.key, required this.transactionId});

  final String transactionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(transactionsProvider).valueOrNull ?? [];
    final tx = transactions.where((e) => e.id == transactionId).firstOrNull;
    final categoryMap = ref.watch(categoryMapProvider);

    if (tx == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail transaksi')),
        body: const Center(
          child: Text('Transaksi tidak ditemukan atau sudah dihapus.'),
        ),
      );
    }

    final cat = categoryMap[tx.categoryId];
    final isIncome = tx.type == TransactionType.income;
    final color = isIncome ? MoneyLogColors.income : MoneyLogColors.expense;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail transaksi'),
        actions: [
          IconButton(
            tooltip: 'Ubah transaksi',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AddTransactionScreen(existing: tx),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Hapus transaksi',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Hapus transaksi ini?'),
                  content: const Text(
                    'Transaksi akan dihapus. Kamu masih bisa membatalkannya sesaat setelah itu.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Batal'),
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: MoneyLogColors.expense,
                        minimumSize: const Size(100, 42),
                      ),
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Hapus'),
                    ),
                  ],
                ),
              );
              if (confirmed != true) return;
              final backup = tx;
              await ref
                  .read(transactionsProvider.notifier)
                  .deleteTransaction(tx.id);
              if (!context.mounted) return;
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Transaksi dihapus.'),
                  action: SnackBarAction(
                    label: 'Batal',
                    textColor: Colors.amberAccent,
                    onPressed: () {
                      ref
                          .read(transactionsProvider.notifier)
                          .restoreTransaction(backup);
                    },
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: MoneyLogColors.alpha(MoneyLogColors.primary, 0.14),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      MoneyLogIcons.fromKey(cat?.iconKey ?? 'more'),
                      size: 28,
                      color: MoneyLogColors.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    tx.type.label,
                    style: const TextStyle(
                      color: MoneyLogColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    Money.formatSigned(tx.amount, isIncome: isIncome),
                    style: TextStyle(
                      color: color,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Column(
              children: [
                _InfoRow(
                  label: 'Kategori',
                  value: cat?.name ?? 'Kategori lama',
                ),
                const Divider(),
                _InfoRow(label: 'Sumber dana', value: tx.wallet.label),
                const Divider(),
                _InfoRow(
                  label: 'Tanggal',
                  value: Money.formatTanggalLengkap(
                    Money.parseIsoDate(tx.date),
                  ),
                ),
                const Divider(),
                _InfoRow(
                  label: 'Catatan',
                  value: tx.note.isEmpty ? '-' : tx.note,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: const TextStyle(
                color: MoneyLogColors.textSecondary,
                fontSize: 13.5,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
