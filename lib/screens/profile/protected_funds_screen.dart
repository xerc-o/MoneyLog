import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/icons.dart';
import '../../core/money.dart';
import '../../core/theme.dart';
import '../../models/protected_fund_model.dart';
import '../../providers/app_providers.dart';

/// Pemetaan Dana Minimal Tabungan yang tidak boleh dibelanjakan.
class ProtectedFundsScreen extends ConsumerWidget {
  const ProtectedFundsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final funds = ref.watch(protectedFundsProvider).valueOrNull ?? [];
    final balance = ref.watch(balanceSummaryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Dana Minimal Tabungan')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context, ref),
        backgroundColor: MoneyLogColors.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah pos'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [MoneyLogColors.primary, MoneyLogColors.primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.shield_rounded, color: Colors.white70, size: 18),
                    SizedBox(width: 6),
                    Text(
                      'Total dana terkunci (tidak boleh di-spend)',
                      style: TextStyle(color: Colors.white70, fontSize: 12.5),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  Money.format(balance.totalProtected),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total saldo: ${Money.formatCompact(balance.totalBalance)}',
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    Text(
                      'Aman dipakai: ${Money.formatCompact(balance.safeToSpend)}',
                      style: TextStyle(
                        color: balance.safeToSpend >= 0
                            ? const Color(0xFF9AF0C0)
                            : const Color(0xFFFFD580),
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: MoneyLogColors.primaryTint,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: MoneyLogColors.border),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline_rounded,
                    color: MoneyLogColors.primary, size: 19),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'MoneyLog akan otomatis memberi peringatan bila kamu mencatat pengeluaran yang menembus total dana minimal ini.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: MoneyLogColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (funds.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      size: 40,
                      color: MoneyLogColors.textMuted,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Belum ada pos dana minimal',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Contoh: Rencana belanja besar, tabungan pendidikan, atau kebutuhan mendatang.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: MoneyLogColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            for (final fund in funds) ...[
              _FundCard(
                fund: fund,
                totalBalance: balance.totalBalance,
                onToggle: (active) {
                  ref
                      .read(protectedFundsProvider.notifier)
                      .updateFund(fund.copyWith(isActive: active));
                },
                onEdit: () => _openForm(context, ref, existing: fund),
                onDelete: () => _confirmDelete(context, ref, fund),
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    ProtectedFundModel fund,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus pos dana?'),
        content: Text('Pos "${fund.name}" akan dihapus dari pemetaan dana minimal.'),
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
    if (ok == true) {
      await ref.read(protectedFundsProvider.notifier).deleteFund(fund.id);
    }
  }

  Future<void> _openForm(
    BuildContext context,
    WidgetRef ref, {
    ProtectedFundModel? existing,
  }) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final amountCtrl = TextEditingController(
      text: existing != null
          ? Money.format(existing.minAmount, withSymbol: false)
          : '',
    );
    final noteCtrl = TextEditingController(text: existing?.note ?? '');
    var iconKey = existing?.iconKey ?? 'shield';
    var colorHex = existing?.colorHex ?? '#280155';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            4,
            16,
            MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  existing == null ? 'Pos dana minimal baru' : 'Ubah pos dana',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Nama pos tabungan',
                    hintText: 'Contoh: Belanja besar, pendidikan, kebutuhan mendatang',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [RupiahInputFormatter()],
                  decoration: const InputDecoration(
                    labelText: 'Nominal minimal (terkunci)',
                    prefixText: 'Rp ',
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Ikon & warna',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: MoneyLogIcons.protectedFundKeys.map((k) {
                    final selected = iconKey == k;
                    return InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => setModalState(() => iconKey = k),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: selected
                              ? MoneyLogColors.primary
                              : MoneyLogColors.primaryTint,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          MoneyLogIcons.fromKey(k),
                          color: selected ? Colors.white : MoneyLogColors.primary,
                          size: 20,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: MoneyLogColors.paletteHex.take(7).map((hex) {
                    final c = MoneyLogColors.fromHex(hex);
                    final selected = colorHex == hex;
                    return InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => setModalState(() => colorHex = hex),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: selected
                              ? Border.all(color: Colors.black, width: 2.2)
                              : null,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Catatan (opsional)',
                    hintText: 'Contoh: Hanya untuk keadaan darurat',
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: () async {
                    final name = nameCtrl.text.trim();
                    final amount = Money.parse(amountCtrl.text);
                    if (name.isEmpty || amount <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Isi nama pos dan nominal lebih dari 0.'),
                        ),
                      );
                      return;
                    }
                    if (existing == null) {
                      await ref.read(protectedFundsProvider.notifier).addFund(
                            name: name,
                            minAmount: amount,
                            colorHex: colorHex,
                            iconKey: iconKey,
                            note: noteCtrl.text.trim(),
                          );
                    } else {
                      await ref
                          .read(protectedFundsProvider.notifier)
                          .updateFund(
                            existing.copyWith(
                              name: name,
                              minAmount: amount,
                              colorHex: colorHex,
                              iconKey: iconKey,
                              note: noteCtrl.text.trim(),
                            ),
                          );
                    }
                    if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                  },
                  child: Text(existing == null ? 'Simpan pos' : 'Simpan perubahan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    nameCtrl.dispose();
    amountCtrl.dispose();
    noteCtrl.dispose();
  }
}

class _FundCard extends StatelessWidget {
  const _FundCard({
    required this.fund,
    required this.totalBalance,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final ProtectedFundModel fund;
  final int totalBalance;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final color = MoneyLogColors.fromHex(fund.colorHex);
    final pct = totalBalance > 0
        ? ((fund.minAmount / totalBalance) * 100).clamp(0, 100).round()
        : 0;

    return Card(
      child: Opacity(
        opacity: fund.isActive ? 1.0 : 0.55,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: MoneyLogColors.alpha(color, 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(MoneyLogIcons.fromKey(fund.iconKey), color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fund.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${Money.format(fund.minAmount)} ($pct% dari saldo)',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12.5,
                        color: color,
                      ),
                    ),
                    if (fund.note.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        fund.note,
                        style: const TextStyle(
                          fontSize: 12,
                          color: MoneyLogColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Switch(
                value: fund.isActive,
                activeThumbColor: MoneyLogColors.primary,
                onChanged: onToggle,
              ),
              PopupMenuButton<String>(
                onSelected: (v) {
                  if (v == 'edit') onEdit();
                  if (v == 'delete') onDelete();
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Ubah')),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      'Hapus',
                      style: TextStyle(color: MoneyLogColors.expense),
                    ),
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
