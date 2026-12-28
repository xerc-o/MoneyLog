import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/icons.dart';
import '../../core/money.dart';
import '../../core/theme.dart';
import '../../providers/app_providers.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _nameCtrl = TextEditingController();
  final _danaCtrl = TextEditingController();
  final _dompetCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _danaCtrl.dispose();
    _dompetCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    setState(() => _saving = true);

    final name = _nameCtrl.text.trim().isEmpty ? 'Saya' : _nameCtrl.text.trim();
    await ref.read(profileProvider.notifier).updateProfile(
          name: name,
          openingDanaSimpan: Money.parse(_danaCtrl.text),
          openingDompetHarian: Money.parse(_dompetCtrl.text),
          onboardingDone: true,
        );
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 18),
              Center(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: MoneyLogColors.primary,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet_rounded,
                    color: Colors.white,
                    size: 36,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Selamat datang di MoneyLog',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: MoneyLogColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Catat keuangan pribadi secara lokal di perangkatmu, pisahkan Dana Simpan dan Dompet Harian, dan wujudkan wishlist impian.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.45,
                  color: MoneyLogColors.textSecondary,
                ),
              ),
              const SizedBox(height: 28),
              const _FeatureBullet(
                icon: Icons.lock_rounded,
                title: '100% Lokal & Privat',
                subtitle:
                    'Semua data tersimpan di HP ini tanpa perlu akun atau internet.',
              ),
              const SizedBox(height: 12),
              const _FeatureBullet(
                iconWidget: ChickenBankIcon(
                  color: MoneyLogColors.primary,
                  size: 22,
                ),
                title: 'Dana Simpan & Dompet Harian',
                subtitle:
                    'Dua kantong saldo: simpanan untuk pengeluaran besar, dompet untuk kebutuhan harian.',
              ),
              const SizedBox(height: 12),
              const _FeatureBullet(
                icon: Icons.star_rounded,
                title: 'Wishlist Motivasi Menabung',
                subtitle:
                    'Pantau progres barang atau impian yang ingin kamu wujudkan.',
              ),
              const SizedBox(height: 28),
              TextField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nama panggilan',
                  hintText: 'Misal: Andi',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _danaCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [RupiahInputFormatter()],
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Saldo awal Dana Simpan (opsional)',
                  hintText: '0',
                  prefixText: 'Rp ',
                  helperText: 'Untuk pengeluaran besar / non-harian.',
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _dompetCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [RupiahInputFormatter()],
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Saldo awal Dompet Harian (opsional)',
                  hintText: '0',
                  prefixText: 'Rp ',
                  helperText: 'Untuk makan, jajan, transport, dan sejenisnya.',
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Total saldo awal: ${Money.format(Money.parse(_danaCtrl.text) + Money.parse(_dompetCtrl.text))}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: MoneyLogColors.primary,
                ),
              ),
              const SizedBox(height: 28),
              FilledButton(
                onPressed: _saving ? null : _submit,
                child: Text(_saving ? 'Menyiapkan...' : 'Mulai pakai MoneyLog'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureBullet extends StatelessWidget {
  const _FeatureBullet({
    this.icon,
    this.iconWidget,
    required this.title,
    required this.subtitle,
  });

  final IconData? icon;
  final Widget? iconWidget;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: MoneyLogColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: const Border.fromBorderSide(
          BorderSide(color: MoneyLogColors.border),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: MoneyLogColors.primarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: iconWidget ??
                  Icon(icon, color: MoneyLogColors.primary, size: 22),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: MoneyLogColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: MoneyLogColors.textSecondary,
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
