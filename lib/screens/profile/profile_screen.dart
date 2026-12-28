import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'balance_adjustment_screen.dart';
import 'data_transfer.dart';
import '../../core/money.dart';
import '../../core/theme.dart';
import '../../providers/app_providers.dart';
import 'category_settings_screen.dart';
import 'advanced_settings_screen.dart';
import 'quick_amounts_screen.dart';

/// Laman Profil (menggantikan laman Keluarga pada aplikasi referensi).
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key, this.scrollController});

  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).valueOrNull;
    final transactions = ref.watch(transactionsProvider).valueOrNull ?? [];
    final quickCount =
        (ref.watch(quickAmountsProvider).valueOrNull ?? []).length;

    const avatarColor = MoneyLogColors.primary;
    final initial = (profile?.name.isNotEmpty ?? false)
        ? profile!.name.trim()[0].toUpperCase()
        : 'S';

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                radius: 26,
                backgroundColor: avatarColor,
                child: Text(
                  initial,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              title: Text(
                profile?.name ?? 'Saya',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: const Text(
                'Penyimpanan lokal perangkat • Pribadi',
                style: TextStyle(
                  fontSize: 12.5,
                  color: MoneyLogColors.textSecondary,
                ),
              ),
              trailing: IconButton(
                tooltip: 'Ubah profil',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => _editProfile(context, ref),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const _SectionTitle('Pengaturan Keuangan'),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const _IconBox(
                    icon: Icons.account_balance_wallet_rounded,
                    color: MoneyLogColors.primary,
                  ),
                  title: const Text('Saldo awal Dana Simpan & Dompet Harian'),
                  subtitle: Text(
                    'Dana Simpan ${Money.format(profile?.openingDanaSimpan ?? 0)} • Dompet Harian ${Money.format(profile?.openingDompetHarian ?? 0)}',
                    style: const TextStyle(fontSize: 12.5),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _editOpeningBalance(context, ref),
                ),
                const Divider(indent: 68),
                ListTile(
                  leading: const _IconBox(
                    icon: Icons.tune_rounded,
                    color: MoneyLogColors.primary,
                  ),
                  title: const Text('Penyesuaian saldo'),
                  subtitle: const Text(
                    'Ubah isi Dompet Harian & Dana Simpan, pindah antar kantong',
                    style: TextStyle(fontSize: 12.5),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const BalanceAdjustmentScreen(),
                      ),
                    );
                  },
                ),
                const Divider(indent: 68),
                ListTile(
                  leading: const _IconBox(
                    icon: Icons.category_rounded,
                    color: MoneyLogColors.primary,
                  ),
                  title: const Text('Kelola kategori'),
                  subtitle: const Text(
                    'Kategori bawaan dan kustom',
                    style: TextStyle(fontSize: 12.5),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const CategorySettingsScreen(),
                      ),
                    );
                  },
                ),
                const Divider(indent: 68),
                ListTile(
                  leading: const _IconBox(
                    icon: Icons.bolt_rounded,
                    color: MoneyLogColors.primary,
                  ),
                  title: const Text('Nominal cepat transaksi'),
                  subtitle: Text(
                    '$quickCount preset tersimpan (10rb, 15rb, dst.)',
                    style: const TextStyle(fontSize: 12.5),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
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
          const _SectionTitle('Data Lokal'),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const _IconBox(
                    icon: Icons.download_rounded,
                    color: MoneyLogColors.primary,
                  ),
                  title: const Text('Ekspor data'),
                  subtitle: Text(
                    'Transaksi saja (CSV) atau semua data (JSON) • '
                    '${transactions.length} transaksi',
                    style: const TextStyle(fontSize: 12.5),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => showExportSheet(context, ref),
                ),
                const Divider(indent: 68),
                ListTile(
                  leading: const _IconBox(
                    icon: Icons.upload_rounded,
                    color: MoneyLogColors.primary,
                  ),
                  title: const Text('Impor data'),
                  subtitle: const Text(
                    'CSV transaksi atau backup JSON, termasuk dari versi lama',
                    style: TextStyle(fontSize: 12.5),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => showImportFlow(context, ref),
                ),
                const Divider(indent: 68),
                ListTile(
                  leading: const _IconBox(
                    icon: Icons.settings_rounded,
                    color: MoneyLogColors.primary,
                  ),
                  title: const Text('Pengaturan lanjutan'),
                  subtitle: const Text(
                    'Penyesuaian, backup/impor, dan reset',
                    style: TextStyle(fontSize: 12.5),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const AdvancedSettingsScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Center(
            child: Text(
              'MoneyLog v1.2.0 • Offline-first',
              style: TextStyle(fontSize: 12, color: MoneyLogColors.textMuted),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _editProfile(BuildContext context, WidgetRef ref) async {
    final profile = ref.read(profileProvider).valueOrNull;
    final ctrl = TextEditingController(text: profile?.name ?? 'Saya');
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ubah profil'),
        content: TextField(
          controller: ctrl,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Nama panggilan'),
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
      ),
    );
    if (ok == true) {
      final name = ctrl.text.trim().isEmpty ? 'Saya' : ctrl.text.trim();
      await ref.read(profileProvider.notifier).updateProfile(name: name);
    }
    ctrl.dispose();
  }

  Future<void> _editOpeningBalance(BuildContext context, WidgetRef ref) async {
    final profile = ref.read(profileProvider).valueOrNull;
    String initial(int v) => v != 0 ? Money.format(v, withSymbol: false) : '';
    final danaCtrl = TextEditingController(
      text: initial(profile?.openingDanaSimpan ?? 0),
    );
    final dompetCtrl = TextEditingController(
      text: initial(profile?.openingDompetHarian ?? 0),
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Saldo awal'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: danaCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [RupiahInputFormatter()],
                onChanged: (_) => setDialogState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Dana Simpan',
                  prefixText: 'Rp ',
                  helperText: 'Untuk pengeluaran besar / non-harian.',
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: dompetCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [RupiahInputFormatter()],
                onChanged: (_) => setDialogState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Dompet Harian',
                  prefixText: 'Rp ',
                  helperText: 'Untuk makan, jajan, transport, dan sejenisnya.',
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Total saldo awal: ${Money.format(Money.parse(danaCtrl.text) + Money.parse(dompetCtrl.text))}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: MoneyLogColors.primary,
                ),
              ),
            ],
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
        ),
      ),
    );
    if (ok == true) {
      await ref.read(profileProvider.notifier).updateProfile(
            openingDanaSimpan: Money.parse(danaCtrl.text),
            openingDompetHarian: Money.parse(dompetCtrl.text),
          );
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Saldo awal tersimpan.')));
      }
    }
    danaCtrl.dispose();
    dompetCtrl.dispose();
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: MoneyLogColors.textSecondary,
        ),
      ),
    );
  }
}

class _IconBox extends StatelessWidget {
  const _IconBox({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: MoneyLogColors.alpha(color, 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color, size: 21),
    );
  }
}
