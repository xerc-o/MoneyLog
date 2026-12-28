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
const int kBackupVersion = 1;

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
  if (version is! int || version > kBackupVersion) {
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
    text:
        'Backup MoneyLog — simpan file ini untuk memulihkan data '
        'di perangkat lain.',
  );
  return fileName;
}

/// Minta pengguna memilih file backup, kembalikan tabelnya.
/// `null` bila pengguna membatalkan pilihan file.
Future<Map<String, List<Map<String, Object?>>>?> pickBackupFile() async {
  final picked = await FilePicker.platform.pickFiles(
    type: FileType.custom,
    allowedExtensions: ['json'],
    withData: true,
  );
  if (picked == null || picked.files.isEmpty) return null;
  final file = picked.files.single;
  final String raw;
  if (file.bytes != null) {
    raw = utf8.decode(file.bytes!);
  } else if (file.path != null) {
    raw = await File(file.path!).readAsString();
  } else {
    throw const FormatException('File backup tidak bisa dibaca.');
  }
  return parseBackupJson(raw);
}
