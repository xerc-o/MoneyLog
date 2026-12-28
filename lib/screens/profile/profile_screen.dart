import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/csv_export.dart';
import '../../core/enums.dart';
import '../../core/money.dart';
import '../../core/theme.dart';
import '../../providers/app_providers.dart';
import 'category_settings_screen.dart';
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
                    icon: Icons.savings_rounded,
                    color: MoneyLogColors.primary,
                  ),
                  title: const Text('Dana Simpan'),
                  subtitle: Text(
                    (profile?.maskSavingsBalance ?? true)
                        ? '••••••'
                        : Money.format(balance.savingsBalance),
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  trailing: IconButton(
                    tooltip: (profile?.maskSavingsBalance ?? true)
                        ? 'Tampilkan saldo'
                        : 'Samarkan saldo',
                    icon: Icon(
                      (profile?.maskSavingsBalance ?? true)
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                    onPressed: () => ref.read(profileProvider.notifier).updateProfile(
                          maskSavingsBalance:
                              !(profile?.maskSavingsBalance ?? true),
                        ),
                  ),
                  onTap: () =>
                      _editOpeningBalance(context, ref, WalletType.savings),
                ),
                const Divider(indent: 68),
                ListTile(
                  leading: _IconBox(
                    icon: Icons.account_balance_wallet_rounded,
                    color: MoneyLogColors.primary,
                  ),
                  title: const Text('Dompet Harian'),
                  subtitle: Text(
                    (profile?.maskDailyBalance ?? true)
                        ? '••••••'
                        : Money.format(balance.dailyBalance),
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  trailing: IconButton(
                    tooltip: (profile?.maskDailyBalance ?? true)
                        ? 'Tampilkan saldo'
                        : 'Samarkan saldo',
                    icon: Icon(
                      (profile?.maskDailyBalance ?? true)
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                    onPressed: () => ref.read(profileProvider.notifier).updateProfile(
                          maskDailyBalance:
                              !(profile?.maskDailyBalance ?? true),
                        ),
                  ),
                  onTap: () =>
                      _editOpeningBalance(context, ref, WalletType.daily),
                ),
                const Divider(indent: 68),
                ListTile(
                  leading: _IconBox(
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
                  leading: _IconBox(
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
                  leading: _IconBox(
                    icon: Icons.download_rounded,
                    color: MoneyLogColors.primary,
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
              ],
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ExpansionTile(
              leading: const Icon(
                Icons.settings_outlined,
                color: MoneyLogColors.primary,
              ),
              title: const Text('Pengaturan lanjutan'),
              children: [
                ListTile(
                  leading: _IconBox(
                    icon: Icons.swap_horiz_rounded,
                    color: MoneyLogColors.primary,
                  ),
                  title: const Text('Cadangkan / pindahkan data'),
                  subtitle: const Text(
                    'Ekspor dan pulihkan semua data di perangkat lain',
                    style: TextStyle(fontSize: 12.5),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showBackupOptions(context, ref),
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
                    'Hapus seluruh data MoneyLog dari perangkat ini',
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

  Future<void> _editOpeningBalance(
    BuildContext context,
    WidgetRef ref,
    WalletType wallet,
  ) async {
    final profile = ref.read(profileProvider).valueOrNull;
    final current = wallet == WalletType.savings
        ? profile?.openingSavingsBalance ?? 0
        : profile?.openingDailyBalance ?? 0;
    final ctrl = TextEditingController(
      text: current > 0 ? Money.format(current, withSymbol: false) : '',
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Ubah saldo awal ${wallet.label}'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [RupiahInputFormatter()],
          decoration: const InputDecoration(
            labelText: wallet.label,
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
          .updateProfile(
            openingSavingsBalance: wallet == WalletType.savings
                ? Money.parse(ctrl.text)
                : null,
            openingDailyBalance: wallet == WalletType.daily
                ? Money.parse(ctrl.text)
                : null,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Saldo awal tersimpan.')),
        );
      }
    }
    ctrl.dispose();
  }

  Future<void> _showBackupOptions(BuildContext context, WidgetRef ref) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.ios_share_rounded),
              title: const Text('Ekspor cadangan JSON'),
              subtitle: const Text(
                'Termasuk saldo, kategori, transaksi, dan wishlist',
              ),
              onTap: () => Navigator.pop(context, 'export'),
            ),
            ListTile(
              leading: const Icon(Icons.content_paste_go_rounded),
              title: const Text('Pulihkan dari JSON'),
              subtitle: const Text('Tempel isi berkas cadangan MoneyLog'),
              onTap: () => Navigator.pop(context, 'import'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted || choice == null) return;
    if (choice == 'export') {
      try {
        final data = await ref.read(databaseProvider).exportAllData();
        final dir = await getTemporaryDirectory();
        final file = File('${dir.path}/moneylog-cadangan.json');
        await file.writeAsString(
          const JsonEncoder.withIndent('  ').convert(data),
          flush: true,
        );
        await Share.shareXFiles(
          [XFile(file.path, mimeType: 'application/json')],
          text: 'Cadangan data MoneyLog',
        );
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal mengekspor cadangan: $e')),
          );
        }
      }
    } else {
      await _importBackup(context, ref);
    }
  }

  Future<void> _importBackup(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pulihkan cadangan'),
        content: SizedBox(
          width: 520,
          child: TextField(
            controller: controller,
            minLines: 5,
            maxLines: 10,
            decoration: const InputDecoration(
              hintText: 'Tempel isi berkas moneylog-cadangan.json',
              alignLabelWithHint: true,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Pulihkan'),
          ),
        ],
      ),
    );
    if (accepted != true) {
      controller.dispose();
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ganti semua data?'),
        content: const Text(
          'Data yang ada di perangkat ini akan diganti dengan isi cadangan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ganti data'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      try {
        final decoded = jsonDecode(controller.text);
        if (decoded is! Map<String, dynamic>) {
          throw const FormatException('Berkas bukan cadangan JSON MoneyLog.');
        }
        await importAppData(ref, decoded);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Cadangan berhasil dipulihkan.')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal memulihkan cadangan: $e')),
          );
        }
      }
    }
    controller.dispose();
  }

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset semua data?'),
        content: const Text(
          'Semua transaksi, wishlist, saldo, dan kategori kustom akan dihapus permanen dari perangkat ini.',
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
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: MoneyLogColors.alpha(color, 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color, size: 23),
    );
  }
}
