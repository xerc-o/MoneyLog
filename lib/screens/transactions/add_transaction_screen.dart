import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/enums.dart';
import '../../core/icons.dart';
import '../../core/money.dart';
import '../../core/theme.dart';
import '../../models/transaction_model.dart';
import '../../providers/app_providers.dart';
import '../profile/category_settings_screen.dart';
import '../profile/quick_amounts_screen.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({super.key, this.existing});

  final TransactionModel? existing;

  @override
  ConsumerState<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  late TransactionType _type;
  late TextEditingController _amountCtrl;
  late TextEditingController _noteCtrl;
  late DateTime _selectedDate;
  String? _selectedCategoryId;
  late WalletType _wallet;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _type = e?.type ?? TransactionType.expense;
    _amountCtrl = TextEditingController(
      text: e != null ? Money.format(e.amount, withSymbol: false) : '',
    );
    _noteCtrl = TextEditingController(text: e?.note ?? '');
    _selectedDate = e != null ? Money.parseIsoDate(e.date) : DateTime.now();
    _selectedCategoryId = e?.categoryId;
    _wallet = e?.wallet ?? WalletType.daily;
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<bool> _confirmIfBalanceGoesNegative(int amount) async {
    if (_type != TransactionType.expense) return true;
    final summary = ref.read(balanceSummaryProvider);
    var current = _wallet == WalletType.savings
        ? summary.savingsBalance
        : summary.dailyBalance;
    final old = widget.existing;
    if (old != null && old.wallet == _wallet) {
      current += old.type == TransactionType.expense ? old.amount : -old.amount;
    }
    final projected = current - amount;
    if (projected >= 0) return true;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Saldo dompet menjadi minus'),
        content: Text(
          'Pengeluaran ini membuat saldo ${_wallet.label} menjadi ${Money.format(projected)}. Tetap simpan transaksi?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: MoneyLogColors.warning,
              minimumSize: const Size(120, 42),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Tetap simpan'),
          ),
        ],
      ),
    );
    return result == true;
  }

  Future<void> _save() async {
    if (_saving) return;
    final amount = Money.parse(_amountCtrl.text);
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jumlah transaksi harus lebih dari 0.')),
      );
      return;
    }
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih kategorinya dulu ya.')),
      );
      return;
    }

    final ok = await _confirmIfBalanceGoesNegative(amount);
    if (!ok) return;

    setState(() => _saving = true);
    final isoDate = Money.toIsoDate(_selectedDate);
    if (_isEditing) {
      final updated = widget.existing!.copyWith(
        type: _type,
        wallet: _wallet,
        amount: amount,
        categoryId: _selectedCategoryId,
        date: isoDate,
        note: _noteCtrl.text.trim(),
      );
      await ref.read(transactionsProvider.notifier).updateTransaction(updated);
    } else {
      await ref.read(transactionsProvider.notifier).addTransaction(
            type: _type,
            wallet: _wallet,
            amount: amount,
            categoryId: _selectedCategoryId!,
            date: isoDate,
            note: _noteCtrl.text.trim(),
          );
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEditing ? 'Perubahan tersimpan.' : 'Transaksi tersimpan.',
        ),
      ),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final categories = (ref.watch(categoriesProvider).valueOrNull ?? [])
        .where((c) => c.type == _type && (!c.isArchived || c.id == _selectedCategoryId))
        .toList();
    final balance = ref.watch(balanceSummaryProvider);
    final profile = ref.watch(profileProvider).valueOrNull;
    final hideWalletBalance = _wallet == WalletType.savings
        ? profile?.maskSavingsBalance ?? true
        : profile?.maskDailyBalance ?? true;
    final quickAmounts = [
      ...(ref.watch(quickAmountsProvider).valueOrNull ?? [])
    ]..sort((a, b) => a.amount.compareTo(b.amount));
    final currentAmount = Money.parse(_amountCtrl.text);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Ubah transaksi' : 'Catat transaksi'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<TransactionType>(
            segments: const [
              ButtonSegment(
                value: TransactionType.expense,
                label: Text('Pengeluaran'),
                icon: Icon(Icons.arrow_upward_rounded),
              ),
              ButtonSegment(
                value: TransactionType.income,
                label: Text('Pemasukan'),
                icon: Icon(Icons.arrow_downward_rounded),
              ),
            ],
            selected: {_type},
            onSelectionChanged: (set) {
              setState(() {
                _type = set.first;
                _selectedCategoryId = null;
              });
            },
          ),
          const SizedBox(height: 16),
          const Text(
            'Sumber dana',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
          const SizedBox(height: 8),
          SegmentedButton<WalletType>(
            segments: const [
              ButtonSegment(
                value: WalletType.daily,
                label: Text('Dompet Harian'),
                icon: Icon(Icons.account_balance_wallet_rounded),
              ),
              ButtonSegment(
                value: WalletType.savings,
                label: Text('Dana Simpan'),
                icon: Icon(Icons.savings_rounded),
              ),
            ],
            selected: {_wallet},
            onSelectionChanged: (selection) =>
                setState(() => _wallet = selection.first),
          ),
          if (_type == TransactionType.expense) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: (_wallet == WalletType.savings
                            ? balance.savingsBalance
                            : balance.dailyBalance) >=
                        0
                    ? MoneyLogColors.primaryTint
                    : MoneyLogColors.warningSoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: (_wallet == WalletType.savings
                              ? balance.savingsBalance
                              : balance.dailyBalance) >=
                          0
                      ? MoneyLogColors.border
                      : const Color(0xFFF3C68F),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.account_balance_wallet_rounded,
                    size: 18,
                    color: (_wallet == WalletType.savings
                                ? balance.savingsBalance
                                : balance.dailyBalance) >=
                            0
                        ? MoneyLogColors.primary
                        : MoneyLogColors.warning,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Sisa ${_wallet.label}: ${hideWalletBalance ? '••••••' : Money.format(_wallet == WalletType.savings ? balance.savingsBalance : balance.dailyBalance)}',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: (_wallet == WalletType.savings
                                    ? balance.savingsBalance
                                    : balance.dailyBalance) >=
                                0
                            ? MoneyLogColors.primary
                            : MoneyLogColors.warning,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          TextField(
            controller: _amountCtrl,
            keyboardType: TextInputType.number,
            inputFormatters: [RupiahInputFormatter()],
            onChanged: (_) => setState(() {}),
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
            decoration: const InputDecoration(
              labelText: 'Nominal',
              prefixText: 'Rp ',
              hintText: '0',
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ...quickAmounts.map((preset) {
                final selected = currentAmount == preset.amount;
                return ChoiceChip(
                  label: Text(Money.formatShortPreset(preset.amount)),
                  selected: selected,
                  selectedColor: MoneyLogColors.primary,
                  labelStyle: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : MoneyLogColors.primary,
                  ),
                  onSelected: (_) {
                    final formatted =
                        Money.format(preset.amount, withSymbol: false);
                    setState(() {
                      _amountCtrl.value = TextEditingValue(
                        text: formatted,
                        selection: TextSelection.collapsed(
                          offset: formatted.length,
                        ),
                      );
                    });
                  },
                );
              }),
              ActionChip(
                avatar: const Icon(
                  Icons.tune_rounded,
                  size: 16,
                  color: MoneyLogColors.primary,
                ),
                label: const Text(
                  'Atur',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: MoneyLogColors.primary,
                  ),
                ),
                backgroundColor: MoneyLogColors.primaryTint,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const QuickAmountsScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'Kategori',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: 10),
          if (categories.isEmpty)
            const Text(
              'Belum ada kategori untuk jenis ini. Tambahkan dari menu Profil > Kelola kategori.',
              style: TextStyle(color: MoneyLogColors.textSecondary, fontSize: 13),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: categories.map((cat) {
                final selected = _selectedCategoryId == cat.id;
                return ChoiceChip(
                  selected: selected,
                  avatar: Icon(
                    MoneyLogIcons.fromKey(cat.iconKey),
                    size: 20,
                    color: selected ? Colors.white : MoneyLogColors.primary,
                  ),
                  selectedColor: MoneyLogColors.primary,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : MoneyLogColors.textPrimary,
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                  label: Text(cat.name),
                  onSelected: (_) =>
                      setState(() => _selectedCategoryId = cat.id),
                );
              }).toList(),
            ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const CategorySettingsScreen(),
                ),
              );
              if (mounted) setState(() => _selectedCategoryId = null);
            },
            icon: const Icon(Icons.add_rounded),
            label: const Text('Tambah / atur kategori'),
          ),
          const SizedBox(height: 18),
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: _pickDate,
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Tanggal',
                prefixIcon: Icon(Icons.calendar_today_rounded, size: 19),
              ),
              child: Text(Money.formatTanggalLengkap(_selectedDate)),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _noteCtrl,
            maxLines: 2,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Catatan (opsional)',
              hintText: 'Contoh: Makan siang, gaji bulanan, dll.',
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(
              _saving
                  ? 'Menyimpan...'
                  : (_isEditing ? 'Simpan perubahan' : 'Simpan transaksi'),
            ),
          ),
        ],
      ),
    );
  }
}
