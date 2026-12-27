import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/csv_export.dart';
import '../../core/money.dart';
import '../../core/theme.dart';
import '../../providers/app_providers.dart';
import 'category_settings_screen.dart';
import 'protected_funds_screen.dart';
import 'quick_amounts_screen.dart';

/// Laman Profil (menggantikan laman Keluarga pada aplikasi referensi).
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).valueOrNull;
    final balance = ref.watch(balanceSummaryProvider);
    final transactions = ref.watch(transactionsProvider).valueOrNull ?? [];
    final categoryMap = ref.watch(categoryMapProvider);
    final funds = ref.watch(protectedFundsProvider).valueOrNull ?? [];
    final activeFundCount = funds.where((f) => f.isActive).length;
    final quickCount = (ref.watch(quickAmountsProvider).valueOrNull ?? []).length;

    final avatarColor =
        MoneyLogColors.fromHex(profile?.avatarColor ?? '#280155');
    final initial = (profile?.name.isNotEmpty ?? false)
        ? profile!.name.trim()[0].toUpperCase()
        : 'S';

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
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
                  leading: _IconBox(
                    icon: Icons.shield_rounded,
                    color: MoneyLogColors.primary,
                  ),
                  title: const Text('Pemetaan Dana Minimal'),
                  subtitle: Text(
                    activeFundCount == 0
                        ? 'Atur tabungan wajib yang tidak boleh dibelanjakan'
                        : '$activeFundCount pos aktif • Terkunci ${Money.format(balance.totalProtected)}',
                    style: const TextStyle(fontSize: 12.5),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ProtectedFundsScreen(),
                      ),
                    );
                  },
                ),
                const Divider(indent: 68),
                ListTile(
                  leading: _IconBox(
                    icon: Icons.account_balance_wallet_rounded,
                    color: MoneyLogColors.income,
                  ),
                  title: const Text('Saldo awal'),
                  subtitle: Text(
                    Money.format(profile?.openingBalance ?? 0),
                    style: const TextStyle(fontSize: 12.5),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _editOpeningBalance(context, ref),
                ),
                const Divider(indent: 68),
                ListTile(
                  leading: _IconBox(
                    icon: Icons.category_rounded,
                    color: const Color(0xFF6D4C9F),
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
                  leading: _IconBox(
                    icon: Icons.bolt_rounded,
                    color: const Color(0xFFEF6C00),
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
                  leading: _IconBox(
                    icon: Icons.download_rounded,
                    color: const Color(0xFF00838F),
                  ),
                  title: const Text('Ekspor transaksi (CSV)'),
                  subtitle: Text(
                    '${transactions.length} transaksi tersimpan di perangkat',
                    style: const TextStyle(fontSize: 12.5),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: transactions.isEmpty
                      ? null
                      : () async {
                          try {
                            final fileName =
                                await exportAndShareTransactionsCsv(
                              transactions: transactions,
                              categoryMap: categoryMap,
                            );
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('CSV siap dibagikan: $fileName'),
                              ),
                            );
                          } catch (e) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Gagal ekspor CSV: $e')),
                            );
                          }
                        },
                ),
                const Divider(indent: 68),
                ListTile(
                  leading: _IconBox(
                    icon: Icons.delete_forever_rounded,
                    color: MoneyLogColors.expense,
                  ),
                  title: const Text(
                    'Reset semua data lokal',
                    style: TextStyle(color: MoneyLogColors.expense),
                  ),
                  subtitle: const Text(
                    'Hapus seluruh transaksi, wishlist, dan pos tabungan',
                    style: TextStyle(fontSize: 12.5),
                  ),
                  onTap: () => _confirmReset(context, ref),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Center(
            child: Text(
              'MoneyLog v1.0.0 • Offline-first',
              style: TextStyle(
                fontSize: 12,
                color: MoneyLogColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _editProfile(BuildContext context, WidgetRef ref) async {
    final profile = ref.read(profileProvider).valueOrNull;
    final ctrl = TextEditingController(text: profile?.name ?? 'Saya');
    var colorHex = profile?.avatarColor ?? '#280155';

    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Ubah profil'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: ctrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Nama panggilan'),
              ),
              const SizedBox(height: 14),
              const Text(
                'Warna profil',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: MoneyLogColors.paletteHex.take(7).map((hex) {
                  final c = MoneyLogColors.fromHex(hex);
                  final selected = colorHex == hex;
                  return InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => setDialogState(() => colorHex = hex),
                    child: Container(
                      width: 32,
                      height: 32,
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
      final name = ctrl.text.trim().isEmpty ? 'Saya' : ctrl.text.trim();
      await ref
          .read(profileProvider.notifier)
          .updateProfile(name: name, avatarColor: colorHex);
    }
    ctrl.dispose();
  }

  Future<void> _editOpeningBalance(BuildContext context, WidgetRef ref) async {
    final profile = ref.read(profileProvider).valueOrNull;
    final ctrl = TextEditingController(
      text: (profile?.openingBalance ?? 0) > 0
          ? Money.format(profile!.openingBalance, withSymbol: false)
          : '',
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ubah saldo awal'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [RupiahInputFormatter()],
          decoration: const InputDecoration(
            labelText: 'Saldo awal',
            prefixText: 'Rp ',
            helperText: 'Titik mulai saldo, tidak dihitung pemasukan bulan ini.',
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
      ),
    );
    if (ok == true) {
      await ref
          .read(profileProvider.notifier)
          .updateProfile(openingBalance: Money.parse(ctrl.text));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Saldo awal tersimpan.')),
        );
      }
    }
    ctrl.dispose();
  }

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset semua data?'),
        content: const Text(
          'Semua transaksi, wishlist, pos dana minimal tabungan, dan kategori kustom akan dihapus permanen dari perangkat ini.',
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
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await resetAllAppData(ref);
    }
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
