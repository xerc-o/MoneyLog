import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/database_helper.dart';
import 'money.dart';

/// Backup MoneyLog: satu file JSON yang bisa dipindah ke perangkat lain
/// lalu dipulihkan lewat Pengaturan lanjutan > Pulihkan dari file backup.
const String kBackupFormat = 'moneylog-backup';
const int kBackupVersion = 2;

String buildBackupJson(
  Map<String, List<Map<String, Object?>>> tables, {
  DateTime? exportedAt,
}) {
  return const JsonEncoder.withIndent('  ').convert({
    'format': kBackupFormat,
    'version': kBackupVersion,
    'exported_at': (exportedAt ?? DateTime.now()).toIso8601String(),
    'tables': tables,
  });
}

/// Parse + validasi file backup. Melempar [FormatException] bila tidak valid.
Map<String, List<Map<String, Object?>>> parseBackupJson(String raw) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map) {
    throw const FormatException('File backup tidak dikenali.');
  }
  if (decoded['format'] != kBackupFormat) {
    throw const FormatException(
      'Ini bukan file backup MoneyLog. Pilih file .json hasil ekspor MoneyLog.',
    );
  }
  final version = decoded['version'];
  if (version != null && (version is! int || version > kBackupVersion)) {
    throw const FormatException(
      'Versi backup lebih baru dari aplikasi ini. Perbarui MoneyLog dulu.',
    );
  }
  final tables = decoded['tables'];
  if (tables is! Map) {
    throw const FormatException('File backup rusak: data tabel tidak ada.');
  }
  final result = <String, List<Map<String, Object?>>>{};
  for (final table in DatabaseHelper.backupTables) {
    final rows = tables[table];
    if (rows == null) {
      result[table] = const [];
      continue;
    }
    if (rows is! List) {
      throw FormatException('File backup rusak: tabel $table tidak valid.');
    }
    result[table] = rows.map((row) {
      if (row is! Map) {
        throw FormatException('File backup rusak: baris $table tidak valid.');
      }
      return row.map((k, v) => MapEntry(k.toString(), v));
    }).toList();
  }
  if ((result['profile'] ?? const []).isEmpty) {
    throw const FormatException('File backup rusak: profil tidak ada.');
  }
  return normalizeBackupTables(result);
}

/// Lengkapi data backup lama agar cocok dengan skema sekarang:
/// profil lama hanya punya opening_balance, transaksi lama belum
/// punya wallet, dan kolom penyesuaian baru belum ada. Nilai yang
/// sudah ada tidak diubah.
Map<String, List<Map<String, Object?>>> normalizeBackupTables(
  Map<String, List<Map<String, Object?>>> tables,
) {
  final result = {
    for (final e in tables.entries)
      e.key: e.value.map((r) => Map<String, Object?>.from(r)).toList(),
  };
  final now = DateTime.now().toIso8601String();

  for (final profile in result['profile'] ?? const []) {
    final hasSplit = profile['opening_dana_simpan'] != null ||
        profile['opening_dompet_harian'] != null;
    if (!hasSplit) {
      profile['opening_dana_simpan'] = 0;
      profile['opening_dompet_harian'] =
          (profile['opening_balance'] as num?)?.toInt() ?? 0;
    }
    profile['hide_dana_simpan'] ??= 1;
    profile['hide_dompet_harian'] ??= 1;
    profile['default_wallet'] ??= 'daily';
    profile['default_tx_type'] ??= 'expense';
    profile['avatar_color'] ??= '#280155';
    profile['onboarding_done'] ??= 1;
    profile['updated_at'] ??= now;
  }
  for (final tx in result['transactions'] ?? const []) {
    tx['wallet'] ??= 'daily';
    tx['note'] ??= '';
    tx['created_at'] ??= tx['date'] ?? now;
    tx['updated_at'] ??= tx['created_at'];
  }
  for (final cat in result['categories'] ?? const []) {
    cat['icon_key'] ??= 'more';
    cat['color_hex'] ??= '#280155';
    cat['is_default'] ??= 0;
    cat['is_archived'] ??= 0;
    cat['sort_order'] ??= 0;
    cat['created_at'] ??= now;
  }
  for (final wl in result['wishlists'] ?? const []) {
    wl['saved_amount'] ??= 0;
    wl['priority'] ??= 2;
    wl['icon_key'] ??= 'star';
    wl['color_hex'] ??= '#280155';
    wl['note'] ??= '';
    wl['is_achieved'] ??= 0;
    wl['created_at'] ??= now;
    wl['updated_at'] ??= now;
  }
  return result;
}

Future<String> exportAndShareBackup(DatabaseHelper db) async {
  final json = buildBackupJson(await db.exportAllTables());
  final dir = await getTemporaryDirectory();
  final stamp = Money.toIsoDate(DateTime.now());
  final fileName = 'moneylog-backup-$stamp.json';
  final file = File('${dir.path}/$fileName');
  await file.writeAsString(json, flush: true);
  await Share.shareXFiles(
    [XFile(file.path, mimeType: 'application/json')],
    text: 'Backup MoneyLog — simpan file ini untuk memulihkan data '
        'di perangkat lain.',
  );
  return fileName;
}

/// Minta pengguna memilih file backup, kembalikan tabelnya.
/// `null` bila pengguna membatalkan pilihan file.
Future<Map<String, List<Map<String, Object?>>>?> pickBackupFile() async {
  final picked = await pickImportFile();
  if (picked == null) return null;
  return parseBackupJson(picked.content);
}

/// File impor yang dipilih pengguna (backup JSON atau CSV transaksi).
class PickedImportFile {
  const PickedImportFile({required this.name, required this.content});

  final String name;
  final String content;

  bool get isCsv => name.toLowerCase().endsWith('.csv');
}

Future<PickedImportFile?> pickImportFile() async {
  final file = await FilePicker.pickFile(
    type: FileType.custom,
    allowedExtensions: ['json', 'csv'],
  );
  if (file == null) return null;
  final raw = utf8.decode(await file.readAsBytes());
  return PickedImportFile(name: file.name, content: raw);
}
