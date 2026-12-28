import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/backup.dart';
import '../../core/theme.dart';
import '../../providers/app_providers.dart';

/// Pengaturan lanjutan: backup/restore antar perangkat dan reset data.
/// Sengaja dipisah dari menu utama agar tidak terketuk tanpa sengaja.
class AdvancedSettingsScreen extends ConsumerWidget {
  const AdvancedSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan lanjutan')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const _IconBox(icon: Icons.backup_rounded),
                  title: const Text('Backup data (file JSON)'),
                  subtitle: const Text(
                    'Simpan / kirim file backup untuk dipakai di perangkat lain',
                    style: TextStyle(fontSize: 12.5),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () async {
                    try {
                      final fileName = await exportAndShareBackup(
                        ref.read(databaseProvider),
                      );
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'File backup siap dibagikan: $fileName',
                          ),
                        ),
                      );
                    } catch (e) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Gagal membuat backup: $e')),
                      );
                    }
                  },
                ),
                const Divider(indent: 68),
                ListTile(
                  leading: const _IconBox(icon: Icons.restore_rounded),
                  title: const Text('Pulihkan dari file backup'),
                  subtitle: const Text(
                    'Impor data MoneyLog dari perangkat lain (mengganti data saat ini)',
                    style: TextStyle(fontSize: 12.5),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _restore(context, ref),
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

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final Map<String, List<Map<String, Object?>>>? tables;
    try {
      tables = await pickBackupFile();
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal membaca file backup: $e')));
      return;
    }
    if (tables == null || !context.mounted) return;

    final txCount = tables['transactions']?.length ?? 0;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pulihkan backup ini?'),
        content: Text(
          'Data saat ini di perangkat ini akan diganti dengan isi backup '
          '($txCount transaksi). Tindakan ini tidak bisa dibatalkan — '
          'buat backup dulu bila ragu.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(110, 42)),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Pulihkan'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(databaseProvider).importAllTables(tables);
      invalidateAllAppData(ref);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data berhasil dipulihkan.')),
      );
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal memulihkan data: $e')));
    }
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
