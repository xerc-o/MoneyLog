import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/enums.dart';
import '../../core/icons.dart';
import '../../core/money.dart';
import '../../core/theme.dart';
import '../../models/transaction_model.dart';
import '../../providers/app_providers.dart';
import '../../models/category_model.dart';
import '../profile/category_form_sheet.dart';
import '../profile/category_settings_screen.dart';
import '../profile/quick_amounts_screen.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({super.key, this.existing, this.initialAmount});

  final TransactionModel? existing;

  /// Nominal awal, misal dari Kalkulator.
  final int? initialAmount;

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
    final profile = ref.read(profileProvider).valueOrNull;
    _type = e?.type ?? profile?.defaultTxType ?? TransactionType.expense;
    _amountCtrl = TextEditingController(
      text: e != null
          ? Money.format(e.amount, withSymbol: false)
          : (widget.initialAmount != null && widget.initialAmount! > 0
              ? Money.format(widget.initialAmount!, withSymbol: false)
              : ''),
    );
    _noteCtrl = TextEditingController(text: e?.note ?? '');
    _selectedDate = e != null ? Money.parseIsoDate(e.date) : DateTime.now();
    _selectedCategoryId = e?.categoryId;
    _wallet = e?.wallet ?? profile?.defaultWallet ?? WalletType.daily;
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

  Future<bool> _confirmIfExceedsWallet(int amount) async {
    if (_type != TransactionType.expense) return true;
    final summary = ref.read(balanceSummaryProvider);
    var projected = summary.balanceOf(_wallet) - amount;
    // Saat mengubah transaksi lama di kantong yang sama, kembalikan
    // dampak lamanya dulu agar proyeksinya akurat.
    final e = widget.existing;
    if (e != null && e.wallet == _wallet) {
      projected += e.type == TransactionType.expense ? e.amount : -e.amount;
    }
    if (projected >= 0) return true;
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Melebihi saldo ${_wallet.label}'),
        content: Text(
          'Pengeluaran ${Money.format(amount)} ini akan membuat '
          '${_wallet.label} menjadi ${Money.format(projected)}.\n\n'
          'Yakin tetap simpan?',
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

  /// Kategori "Lainnya": bisa dipakai apa adanya, diubah namanya/ikonnya,
  /// atau dijadikan kategori baru yang lebih spesifik.
  Future<void> _onLainnyaTapped(CategoryModel lainnya) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(
                Icons.more_horiz_rounded,
                color: MoneyLogColors.primary,
              ),
              title: const Text('Pakai "Lainnya"'),
              subtitle: const Text('Catat transaksi ini sebagai Lainnya'),
              onTap: () => Navigator.pop(context, 'use'),
            ),
            ListTile(
              leading: const Icon(
                Icons.add_circle_outline_rounded,
                color: MoneyLogColors.primary,
              ),
              title: const Text('Buat kategori baru'),
              subtitle: const Text(
                'Misal: Kopi, Servis motor, Bonus — langsung terpilih',
              ),
              onTap: () => Navigator.pop(context, 'new'),
            ),
            ListTile(
              leading: const Icon(
                Icons.edit_outlined,
                color: MoneyLogColors.primary,
              ),
              title: const Text('Ubah kategori "Lainnya"'),
              subtitle: const Text('Ganti nama dan ikonnya'),
              onTap: () => Navigator.pop(context, 'edit'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || action == null) return;
    if (action == 'use') {
      setState(() => _selectedCategoryId = lainnya.id);
    } else if (action == 'new') {
      final created = await showCategoryFormSheet(context, ref, type: _type);
      if (created != null && mounted) {
        setState(() => _selectedCategoryId = created.id);
      }
    } else if (action == 'edit') {
      final edited = await showCategoryFormSheet(
        context,
        ref,
        type: _type,
        existing: lainnya,
      );
      if (edited != null && mounted) {
        setState(() => _selectedCategoryId = edited.id);
      }
    }
  }

  Future<void> _addCategory() async {
    final created = await showCategoryFormSheet(context, ref, type: _type);
    if (created != null && mounted) {
      setState(() => _selectedCategoryId = created.id);
    }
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

    final ok = await _confirmIfExceedsWallet(amount);
    if (!ok) return;

    setState(() => _saving = true);
    final isoDate = Money.toIsoDate(_selectedDate);
    if (_isEditing) {
      final updated = widget.existing!.copyWith(
        type: _type,
        amount: amount,
        categoryId: _selectedCategoryId,
        date: isoDate,
        note: _noteCtrl.text.trim(),
        wallet: _wallet,
      );
      await ref.read(transactionsProvider.notifier).updateTransaction(updated);
    } else {
      await ref.read(transactionsProvider.notifier).addTransaction(
            type: _type,
            amount: amount,
            categoryId: _selectedCategoryId!,
            date: isoDate,
            note: _noteCtrl.text.trim(),
            wallet: _wallet,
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
        .where(
          (c) =>
              c.type == _type && (!c.isArchived || c.id == _selectedCategoryId),
        )
        .toList();
    final quickAmounts = [
      ...(ref.watch(quickAmountsProvider).valueOrNull ?? []),
    ]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    final currentAmount = Money.parse(_amountCtrl.text);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Ubah transaksi' : 'Catat transaksi'),
      ),
      // Tombol Simpan selalu terlihat, tidak tenggelam oleh chip.
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(
              _saving
                  ? 'Menyimpan...'
                  : (_isEditing ? 'Simpan perubahan' : 'Simpan transaksi'),
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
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
          const SizedBox(height: 14),
          const Text(
            'Sumber dana',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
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
                icon: ChickenBankIcon(size: 18),
              ),
            ],
            selected: {_wallet},
            onSelectionChanged: (set) => setState(() => _wallet = set.first),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _amountCtrl,
            keyboardType: TextInputType.number,
            inputFormatters: [RupiahInputFormatter()],
            onChanged: (_) => setState(() {}),
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            decoration: const InputDecoration(
              labelText: 'Nominal',
              prefixText: 'Rp ',
              hintText: '0',
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final preset in quickAmounts) ...[
                  Builder(
                    builder: (context) {
                      final selected = currentAmount == preset.amount;
                      return ChoiceChip(
                        label: Text(Money.formatShortPreset(preset.amount)),
                        selected: selected,
                        selectedColor: MoneyLogColors.primary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        labelStyle: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color:
                              selected ? Colors.white : MoneyLogColors.primary,
                        ),
                        onSelected: (_) {
                          final formatted = Money.format(
                            preset.amount,
                            withSymbol: false,
                          );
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
                    },
                  ),
                  const SizedBox(width: 8),
                ],
                ActionChip(
                  avatar: const Icon(
                    Icons.tune_rounded,
                    size: 19,
                    color: MoneyLogColors.primary,
                  ),
                  label: const Text(
                    'Atur',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: MoneyLogColors.primary,
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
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
          ),
          const SizedBox(height: 18),
          const Text(
            'Kategori',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final cat in categories) ...[
                  Builder(
                    builder: (context) {
                      final selected = _selectedCategoryId == cat.id;
                      final isLainnya =
                          cat.name.trim().toLowerCase() == 'lainnya';
                      return ChoiceChip(
                        selected: selected,
                        avatar: MoneyLogIcons.widget(
                          cat.iconKey,
                          size: 18,
                          color:
                              selected ? Colors.white : MoneyLogColors.primary,
                        ),
                        selectedColor: MoneyLogColors.primary,
                        labelStyle: TextStyle(
                          color: selected
                              ? Colors.white
                              : MoneyLogColors.textPrimary,
                          fontWeight:
                              selected ? FontWeight.w600 : FontWeight.w500,
                        ),
                        label: Text(cat.name),
                        onSelected: (_) {
                          if (isLainnya && !selected) {
                            _onLainnyaTapped(cat);
                          } else {
                            setState(() => _selectedCategoryId = cat.id);
                          }
                        },
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                ],
                ActionChip(
                  avatar: const Icon(
                    Icons.add_rounded,
                    size: 18,
                    color: MoneyLogColors.primary,
                  ),
                  label: const Text(
                    'Kategori baru',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: MoneyLogColors.primary,
                    ),
                  ),
                  backgroundColor: MoneyLogColors.primaryTint,
                  onPressed: _addCategory,
                ),
                const SizedBox(width: 8),
                ActionChip(
                  avatar: const Icon(
                    Icons.tune_rounded,
                    size: 18,
                    color: MoneyLogColors.primary,
                  ),
                  label: const Text(
                    'Atur kategori',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: MoneyLogColors.primary,
                    ),
                  ),
                  backgroundColor: MoneyLogColors.primaryTint,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            CategorySettingsScreen(initialType: _type),
                      ),
                    );
                  },
                ),
              ],
            ),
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
        ],
      ),
    );
  }
}
