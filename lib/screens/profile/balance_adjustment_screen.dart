import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/enums.dart';
import '../../core/icons.dart';
import '../../core/money.dart';
import '../../core/theme.dart';
import '../../providers/app_providers.dart';

/// Penyesuaian saldo: ubah isi Dompet Harian & Dana Simpan saat ini
/// (misal setelah hitung uang fisik), atau pindahkan antar kantong.
/// Riwayat transaksi tidak diubah — selisihnya diterapkan ke saldo awal.
class BalanceAdjustmentScreen extends ConsumerStatefulWidget {
  const BalanceAdjustmentScreen({super.key});

  @override
  ConsumerState<BalanceAdjustmentScreen> createState() =>
      _BalanceAdjustmentScreenState();
}

class _BalanceAdjustmentScreenState
    extends ConsumerState<BalanceAdjustmentScreen> {
  final _dompetCtrl = TextEditingController();
  final _danaCtrl = TextEditingController();
  final _transferCtrl = TextEditingController();
  WalletType _transferFrom = WalletType.savings;
  bool _initialized = false;
  bool _saving = false;

  @override
  void dispose() {
    _dompetCtrl.dispose();
    _danaCtrl.dispose();
    _transferCtrl.dispose();
    super.dispose();
  }

  void _initFields(int dompet, int dana) {
    if (_initialized) return;
    _initialized = true;
    _dompetCtrl.text = Money.format(dompet, withSymbol: false);
    _danaCtrl.text = Money.format(dana, withSymbol: false);
  }

  Future<void> _saveAdjustment() async {
    final profile = ref.read(profileProvider).valueOrNull;
    if (profile == null || _saving) return;
    final balance = ref.read(balanceSummaryProvider);
    final targetDompet = Money.parse(_dompetCtrl.text);
    final targetDana = Money.parse(_danaCtrl.text);
    setState(() => _saving = true);
    await ref.read(profileProvider.notifier).updateProfile(
          openingDompetHarian: profile.openingDompetHarian +
              (targetDompet - balance.dompetHarian),
          openingDanaSimpan:
              profile.openingDanaSimpan + (targetDana - balance.danaSimpan),
        );
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Saldo disesuaikan.')));
    Navigator.of(context).pop();
  }

  Future<void> _transfer() async {
    final profile = ref.read(profileProvider).valueOrNull;
    final amount = Money.parse(_transferCtrl.text);
    if (profile == null || amount <= 0 || _saving) return;
    setState(() => _saving = true);
    final fromDana = _transferFrom == WalletType.savings;
    await ref.read(profileProvider.notifier).updateProfile(
          openingDanaSimpan:
              profile.openingDanaSimpan + (fromDana ? -amount : amount),
          openingDompetHarian:
              profile.openingDompetHarian + (fromDana ? amount : -amount),
        );
    if (!mounted) return;
    setState(() {
      _saving = false;
      _initialized = false;
      _transferCtrl.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${Money.format(amount)} dipindah ke '
          '${fromDana ? 'Dompet Harian' : 'Dana Simpan'}.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final balance = ref.watch(balanceSummaryProvider);
    _initFields(balance.dompetHarian, balance.danaSimpan);
    final targetDompet = Money.parse(_dompetCtrl.text);
    final targetDana = Money.parse(_danaCtrl.text);

    return Scaffold(
      appBar: AppBar(title: const Text('Penyesuaian saldo')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          const Text(
            'Samakan isi kantong dengan uang aslimu. Riwayat transaksi '
            'tidak diubah, selisihnya yang disesuaikan.',
            style: TextStyle(
              fontSize: 13,
              color: MoneyLogColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.account_balance_wallet_rounded,
                        color: MoneyLogColors.primary,
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Dompet Harian',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Text(
                        'Sekarang ${Money.format(balance.dompetHarian)}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: MoneyLogColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _dompetCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [RupiahInputFormatter()],
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Isi Dompet Harian seharusnya',
                      prefixText: 'Rp ',
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      const ChickenBankIcon(
                        size: 24,
                        color: MoneyLogColors.primary,
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Dana Simpan',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Text(
                        'Sekarang ${Money.format(balance.danaSimpan)}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: MoneyLogColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _danaCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [RupiahInputFormatter()],
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Isi Dana Simpan seharusnya',
                      prefixText: 'Rp ',
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Total setelah disesuaikan: '
                    '${Money.format(targetDompet + targetDana)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: MoneyLogColors.primary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  FilledButton(
                    onPressed: _saving ? null : _saveAdjustment,
                    child: const Text('Simpan penyesuaian'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Pindah antar kantong',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SegmentedButton<WalletType>(
                    segments: const [
                      ButtonSegment(
                        value: WalletType.savings,
                        label: Text('Dana Simpan → Dompet'),
                      ),
                      ButtonSegment(
                        value: WalletType.daily,
                        label: Text('Dompet → Dana Simpan'),
                      ),
                    ],
                    selected: {_transferFrom},
                    onSelectionChanged: (s) =>
                        setState(() => _transferFrom = s.first),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _transferCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [RupiahInputFormatter()],
                    decoration: const InputDecoration(
                      labelText: 'Nominal pindah',
                      prefixText: 'Rp ',
                    ),
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: _saving ? null : _transfer,
                    icon: const Icon(Icons.swap_horiz_rounded),
                    label: const Text('Pindahkan'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
