import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money.dart';
import '../../core/theme.dart';
import '../../models/quick_amount_model.dart';
import '../../providers/app_providers.dart';

/// Menu custom untuk mengatur preset nominal cepat saat menambah transaksi.
class QuickAmountsScreen extends ConsumerWidget {
  const QuickAmountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(quickAmountsProvider).valueOrNull ?? [];
    final sorted = [...items]
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nominal Cepat'),
        actions: [
          IconButton(
            tooltip: 'Kembalikan default',
            icon: const Icon(Icons.restore_rounded),
            onPressed: () => _confirmReset(context, ref),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAmountDialog(context, ref),
        backgroundColor: MoneyLogColors.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah nominal'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: MoneyLogColors.primaryTint,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: MoneyLogColors.border),
            ),
            child: const Row(
              children: [
                Icon(Icons.bolt_rounded, color: MoneyLogColors.primary),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Atur tombol nominal favorit (misal 10rb, 15rb, 25rb, 100rb) agar pencatatan transaksi jadi lebih cepat.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: MoneyLogColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (sorted.isNotEmpty) ...[
            const Text(
              'Pratinjau tombol',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: MoneyLogColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: sorted.map((item) {
                return Chip(
                  backgroundColor: MoneyLogColors.primarySoft,
                  side: BorderSide.none,
                  label: Text(
                    Money.formatShortPreset(item.amount),
                    style: const TextStyle(
                      color: MoneyLogColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
          ],
          const Text(
            'Daftar nominal tersimpan',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: MoneyLogColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          if (sorted.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Belum ada nominal cepat. Ketuk "Tambah nominal" untuk menambahkan.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: MoneyLogColors.textSecondary),
                ),
              ),
            )
          else
            Card(
              child: ReorderableListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: false,
                itemCount: sorted.length,
                onReorder: (oldIndex, newIndex) {
                  final reordered = [...sorted];
                  if (newIndex > oldIndex) newIndex--;
                  final moved = reordered.removeAt(oldIndex);
                  reordered.insert(newIndex, moved);
                  ref
                      .read(quickAmountsProvider.notifier)
                      .reorderAmounts(reordered);
                },
                itemBuilder: (context, i) {
                  final item = sorted[i];
                  return Column(
                    key: ValueKey(item.id),
                    children: [
                      ListTile(
                        leading: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: MoneyLogColors.primarySoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            Money.formatShortPreset(item.amount),
                            style: const TextStyle(
                              color: MoneyLogColors.primary,
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                        title: Text(
                          Money.format(item.amount),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Ubah nominal',
                              icon: const Icon(Icons.edit_outlined, size: 20),
                              onPressed: () => _showAmountDialog(
                                context,
                                ref,
                                existing: item,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Hapus nominal',
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 20,
                                color: MoneyLogColors.expense,
                              ),
                              onPressed: () async {
                                await ref
                                    .read(quickAmountsProvider.notifier)
                                    .deleteAmount(item.id);
                              },
                            ),
                            ReorderableDragStartListener(
                              index: i,
                              child: const Padding(
                                padding: EdgeInsets.all(6),
                                child: Icon(
                                  Icons.drag_handle_rounded,
                                  color: MoneyLogColors.textMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (i != sorted.length - 1) const Divider(height: 1),
                    ],
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _showAmountDialog(
    BuildContext context,
    WidgetRef ref, {
    QuickAmountModel? existing,
  }) async {
    final ctrl = TextEditingController(
      text: existing != null
          ? Money.format(existing.amount, withSymbol: false)
          : '',
    );

    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          final parsed = Money.parse(ctrl.text);
          return AlertDialog(
            title: Text(
              existing == null ? 'Tambah nominal cepat' : 'Ubah nominal cepat',
            ),
            content: TextField(
              controller: ctrl,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [RupiahInputFormatter()],
              onChanged: (_) => setDialogState(() {}),
              decoration: InputDecoration(
                labelText: 'Nominal',
                prefixText: 'Rp ',
                hintText: 'Contoh: 15.000',
                helperText: parsed > 0
                    ? 'Label tombol: ${Money.formatShortPreset(parsed)}'
                    : 'Bebas masukkan nominal berapa saja.',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(100, 42)),
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Simpan'),
              ),
            ],
          );
        },
      ),
    );

    if (ok != true) {
      ctrl.dispose();
      return;
    }

    final amount = Money.parse(ctrl.text);
    ctrl.dispose();
    if (amount <= 0) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nominal harus lebih dari 0.')),
        );
      }
      return;
    }

    final success = existing == null
        ? await ref.read(quickAmountsProvider.notifier).addAmount(amount)
        : await ref
            .read(quickAmountsProvider.notifier)
            .updateAmount(existing, amount);

    if (!context.mounted) return;
    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nominal tersebut sudah ada di daftar.')),
      );
    }
  }

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kembalikan nominal default?'),
        content: const Text(
          'Daftar nominal cepat akan dikembalikan ke 10rb, 15rb, 20rb, 50rb, dan 100rb.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(100, 42)),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(quickAmountsProvider.notifier).resetToDefault();
    }
  }
}
