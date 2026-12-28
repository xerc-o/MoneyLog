import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/backup.dart';
import '../../core/csv_export.dart';
import '../../core/csv_import.dart';
import '../../core/theme.dart';
import '../../providers/app_providers.dart';

/// Pilihan ekspor: transaksi saja (CSV) atau semua data (JSON lengkap
/// berisi profil, saldo, kategori, wishlist, nominal cepat, transaksi).
Future<void> showExportSheet(BuildContext context, WidgetRef ref) async {
  final transactions = ref.read(transactionsProvider).valueOrNull ?? [];
  final categoryMap = ref.read(categoryMapProvider);
  final choice = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(
              Icons.table_chart_rounded,
              color: MoneyLogColors.primary,
            ),
            title: const Text('Transaksi saja (CSV)'),
            subtitle: Text(
              '${transactions.length} transaksi, bisa dibuka di spreadsheet '
              'dan diimpor kembali ke MoneyLog',
            ),
            onTap: () => Navigator.pop(context, 'csv'),
          ),
          ListTile(
            leading: const Icon(
              Icons.backup_rounded,
              color: MoneyLogColors.primary,
            ),
            title: const Text('Semua data (JSON)'),
            subtitle: const Text(
              'Profil, saldo, kategori, wishlist, nominal cepat, dan '
              'transaksi — untuk pindah perangkat',
            ),
            onTap: () => Navigator.pop(context, 'json'),
          ),
        ],
      ),
    ),
  );
  if (choice == null || !context.mounted) return;
  try {
    final fileName = choice == 'csv'
        ? await exportAndShareTransactionsCsv(
            transactions: transactions,
            categoryMap: categoryMap,
          )
        : await exportAndShareBackup(ref.read(databaseProvider));
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('File siap dibagikan: $fileName')));
  } catch (e) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Gagal ekspor: $e')));
  }
}

/// Impor dari file CSV transaksi (termasuk format versi lama) atau
/// backup JSON semua data (termasuk backup versi lama).
Future<void> showImportFlow(BuildContext context, WidgetRef ref) async {
  final PickedImportFile? picked;
  try {
    picked = await pickImportFile();
  } catch (e) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Gagal membaca file: $e')));
    return;
  }
  if (picked == null || !context.mounted) return;

  if (picked.isCsv) {
    await _importCsv(context, ref, picked);
  } else {
    await _importBackup(context, ref, picked);
  }
}

Future<void> _importCsv(
  BuildContext context,
  WidgetRef ref,
  PickedImportFile picked,
) async {
  final List<CsvTransactionRow> rows;
  try {
    rows = parseTransactionsCsv(picked.content);
  } catch (e) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('CSV tidak valid: $e')));
    return;
  }
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Impor transaksi CSV?'),
      content: Text(
        '${rows.length} transaksi dari "${picked.name}" akan ditambahkan. '
        'Kategori yang belum ada dibuat otomatis, dan transaksi yang '
        'persis sama dengan data sekarang dilewati.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(110, 42)),
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Impor'),
        ),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;
  try {
    final (added, skipped) =
        await ref.read(transactionsProvider.notifier).importCsvRows(rows);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$added transaksi diimpor'
          '${skipped > 0 ? ', $skipped duplikat dilewati' : ''}.',
        ),
      ),
    );
  } catch (e) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Gagal impor CSV: $e')));
  }
}

Future<void> _importBackup(
  BuildContext context,
  WidgetRef ref,
  PickedImportFile picked,
) async {
  final Map<String, List<Map<String, Object?>>> tables;
  try {
    tables = parseBackupJson(picked.content);
  } catch (e) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('File backup tidak valid: $e')));
    return;
  }
  final txCount = tables['transactions']?.length ?? 0;
  final catCount = tables['categories']?.length ?? 0;
  if (!context.mounted) return;
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Pulihkan semua data?'),
      content: Text(
        'Data saat ini akan diganti dengan isi "${picked.name}" '
        '($txCount transaksi, $catCount kategori, termasuk profil dan '
        'saldo). Backup dari versi lama tetap didukung. '
        'Tindakan ini tidak bisa dibatalkan.',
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
  if (ok != true || !context.mounted) return;
  try {
    await ref.read(databaseProvider).importAllTables(tables);
    invalidateAllAppData(ref);
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Data berhasil dipulihkan.')));
    Navigator.of(context).popUntil((route) => route.isFirst);
  } catch (e) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Gagal memulihkan data: $e')));
  }
}
