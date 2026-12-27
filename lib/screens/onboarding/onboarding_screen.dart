import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
  final _balanceCtrl = TextEditingController();
  final _minSavingCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _balanceCtrl.dispose();
    _minSavingCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    setState(() => _saving = true);

    final name = _nameCtrl.text.trim().isEmpty ? 'Saya' : _nameCtrl.text.trim();
    final opening = Money.parse(_balanceCtrl.text);
    final minSaving = Money.parse(_minSavingCtrl.text);

    await ref.read(profileProvider.notifier).updateProfile(
          name: name,
          openingBalance: opening,
          onboardingDone: true,
        );

    if (minSaving > 0) {
      await ref.read(protectedFundsProvider.notifier).addFund(
            name: 'Tabungan Minimal',
            minAmount: minSaving,
            colorHex: '#280155',
            iconKey: 'shield',
            note: 'Dana terlindungi yang tidak boleh dibelanjakan.',
          );
    }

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
                'Catat keuangan pribadi secara lokal di perangkatmu, kunci dana minimal tabungan, dan wujudkan wishlist impian.',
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
                subtitle: 'Semua data tersimpan di HP ini tanpa perlu akun atau internet.',
              ),
              const SizedBox(height: 12),
              const _FeatureBullet(
                icon: Icons.shield_rounded,
                title: 'Dana Minimal Terlindungi',
                subtitle: 'Petakan batas tabungan yang tidak boleh dibelanjakan.',
              ),
              const SizedBox(height: 12),
              const _FeatureBullet(
                icon: Icons.star_rounded,
                title: 'Wishlist Motivasi Menabung',
                subtitle: 'Pantau progres barang atau impian yang ingin kamu wujudkan.',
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
                controller: _balanceCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [RupiahInputFormatter()],
                decoration: const InputDecoration(
                  labelText: 'Saldo awal saat ini (opsional)',
                  hintText: '0',
                  prefixText: 'Rp ',
                  helperText: 'Tidak dihitung sebagai pemasukan bulan ini.',
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _minSavingCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [RupiahInputFormatter()],
                decoration: const InputDecoration(
                  labelText: 'Dana minimal tabungan (opsional)',
                  hintText: '0',
                  prefixText: 'Rp ',
                  helperText: 'Nanti bisa ditambah/dipetakan lebih detail di menu Profil.',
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
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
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
            child: Icon(icon, color: MoneyLogColors.primary, size: 22),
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
