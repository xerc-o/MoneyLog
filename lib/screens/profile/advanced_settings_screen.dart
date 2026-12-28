import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/enums.dart';
import '../../core/theme.dart';
import '../../providers/app_providers.dart';
import 'balance_adjustment_screen.dart';
import 'data_transfer.dart';

/// Pengaturan lanjutan: backup/restore antar perangkat dan reset data.
/// Sengaja dipisah dari menu utama agar tidak terketuk tanpa sengaja.
class AdvancedSettingsScreen extends ConsumerWidget {
  const AdvancedSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).valueOrNull;
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan lanjutan')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          const _SectionTitle('Penyesuaian'),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const _IconBox(icon: Icons.tune_rounded),
                  title: const Text('Penyesuaian saldo'),
                  subtitle: const Text(
                    'Ubah isi Dompet Harian & Dana Simpan, pindah antar kantong',
                    style: TextStyle(fontSize: 12.5),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const BalanceAdjustmentScreen(),
                    ),
                  ),
                ),
                const Divider(indent: 68),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Kantong default transaksi baru',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SegmentedButton<WalletType>(
                        segments: const [
                          ButtonSegment(
                            value: WalletType.daily,
                            label: Text('Dompet Harian'),
                          ),
                          ButtonSegment(
                            value: WalletType.savings,
                            label: Text('Dana Simpan'),
                          ),
                        ],
                        selected: {
                          profile?.defaultWallet ?? WalletType.daily,
                        },
                        onSelectionChanged: (sel) => ref
                            .read(profileProvider.notifier)
                            .updateProfile(defaultWallet: sel.first),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Jenis transaksi default',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SegmentedButton<TransactionType>(
                        segments: const [
                          ButtonSegment(
                            value: TransactionType.expense,
                            label: Text('Pengeluaran'),
                          ),
                          ButtonSegment(
                            value: TransactionType.income,
                            label: Text('Pemasukan'),
                          ),
                        ],
                        selected: {
                          profile?.defaultTxType ?? TransactionType.expense,
                        },
                        onSelectionChanged: (sel) => ref
                            .read(profileProvider.notifier)
                            .updateProfile(defaultTxType: sel.first),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const _SectionTitle('Ekspor & impor'),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const _IconBox(icon: Icons.backup_rounded),
                  title: const Text('Ekspor data'),
                  subtitle: const Text(
                    'Transaksi saja (CSV) atau semua data (JSON)',
                    style: TextStyle(fontSize: 12.5),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => showExportSheet(context, ref),
                ),
                const Divider(indent: 68),
                ListTile(
                  leading: const _IconBox(icon: Icons.restore_rounded),
                  title: const Text('Impor data'),
                  subtitle: const Text(
                    'CSV transaksi atau backup JSON, termasuk dari versi lama',
                    style: TextStyle(fontSize: 12.5),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => showImportFlow(context, ref),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const Padding(
            padding: EdgeInsets.only(left: 4),
            child: Text(
              'Zona berbahaya',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: MoneyLogColors.expense,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const _IconBox(
                icon: Icons.delete_forever_rounded,
                danger: true,
              ),
              title: const Text(
                'Reset semua data',
                style: TextStyle(color: MoneyLogColors.expense),
              ),
              subtitle: const Text(
                'Hapus seluruh transaksi, wishlist, dan kategori kustom',
                style: TextStyle(fontSize: 12.5),
              ),
              onTap: () => _confirmReset(context, ref),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset semua data?'),
        content: const Text(
          'Semua transaksi, wishlist, saldo awal Dana Simpan & Dompet '
          'Harian, dan kategori kustom akan dihapus permanen dari '
          'perangkat ini.',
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
    if (ok != true) return;
    // Konfirmasi kedua agar benar-benar tidak sengaja.
    if (!context.mounted) return;
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Yakin? Ini permanen'),
        content: const Text(
          'Data yang sudah direset tidak bisa dikembalikan kecuali '
          'kamu punya file backup.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Tidak jadi'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: MoneyLogColors.expense,
              minimumSize: const Size(120, 42),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ya, reset'),
          ),
        ],
      ),
    );
    if (sure == true) {
      await resetAllAppData(ref);
      if (context.mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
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
  const _IconBox({required this.icon, this.danger = false});

  final IconData icon;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? MoneyLogColors.expense : MoneyLogColors.primary;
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
