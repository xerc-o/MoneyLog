import 'enums.dart';

/// Satu baris transaksi hasil parse CSV (format ekspor MoneyLog,
/// termasuk format lama sebelum ada kolom Sumber).
class CsvTransactionRow {
  const CsvTransactionRow({
    required this.date,
    required this.type,
    required this.categoryName,
    required this.wallet,
    required this.amount,
    required this.note,
  });

  /// ISO yyyy-MM-dd.
  final String date;
  final TransactionType type;
  final String categoryName;
  final WalletType wallet;
  final int amount;
  final String note;
}

/// Parse CSV transaksi MoneyLog dari versi mana pun:
/// - Header baru: Tanggal,Jenis,Kategori,Sumber,Nominal (Rp),Catatan
/// - Header lama: Tanggal,Jenis,Kategori,Nominal,Catatan (tanpa Sumber,
///   semua dianggap Dompet Harian)
/// - Pemisah koma atau titik koma, nominal boleh "Rp 50.000" / 50000,
///   tanggal ISO atau dd/MM/yyyy / dd-MM-yyyy.
/// Baris rusak dilewati; bila tidak ada baris valid, lempar FormatException.
List<CsvTransactionRow> parseTransactionsCsv(String raw) {
  final text = raw.replaceFirst('﻿', '').trim();
  if (text.isEmpty) {
    throw const FormatException('File CSV kosong.');
  }
  final lines = text.split(RegExp(r'\r?\n'));
  final delimiter = lines.first.contains(';') ? ';' : ',';
  final header = _splitCsvLine(lines.first, delimiter)
      .map((h) => h.trim().toLowerCase())
      .toList();

  int col(List<String> names) {
    for (final name in names) {
      final i = header.indexOf(name);
      if (i >= 0) return i;
    }
    return -1;
  }

  final iDate = col(['tanggal', 'date']);
  final iType = col(['jenis', 'tipe', 'type']);
  final iCategory = col(['kategori', 'category']);
  final iWallet = col(['sumber', 'kantong', 'wallet', 'sumber dana']);
  final iAmount = col(['nominal (rp)', 'nominal', 'jumlah', 'amount']);
  final iNote = col(['catatan', 'note', 'keterangan']);
  if (iDate < 0 || iAmount < 0) {
    throw const FormatException(
      'Header CSV tidak dikenali. Pastikan file hasil ekspor MoneyLog.',
    );
  }

  final rows = <CsvTransactionRow>[];
  for (final line in lines.skip(1)) {
    if (line.trim().isEmpty) continue;
    final cells = _splitCsvLine(line, delimiter);
    String cell(int i) => i >= 0 && i < cells.length ? cells[i].trim() : '';

    final date = _parseDate(cell(iDate));
    final amount = _parseAmount(cell(iAmount));
    if (date == null || amount == null || amount <= 0) continue;

    final typeText = cell(iType).toLowerCase();
    final type = (typeText.contains('masuk') || typeText == 'income')
        ? TransactionType.income
        : TransactionType.expense;
    final walletText = cell(iWallet).toLowerCase();
    final wallet = walletText.contains('simpan') || walletText == 'savings'
        ? WalletType.savings
        : WalletType.daily;
    final category = cell(iCategory);
    rows.add(
      CsvTransactionRow(
        date: date,
        type: type,
        categoryName: category.isEmpty ? 'Lainnya' : category,
        wallet: wallet,
        amount: amount,
        note: cell(iNote),
      ),
    );
  }
  if (rows.isEmpty) {
    throw const FormatException('Tidak ada transaksi valid di file CSV.');
  }
  return rows;
}

List<String> _splitCsvLine(String line, String delimiter) {
  final cells = <String>[];
  final buffer = StringBuffer();
  var inQuotes = false;
  for (var i = 0; i < line.length; i++) {
    final ch = line[i];
    if (inQuotes) {
      if (ch == '"') {
        if (i + 1 < line.length && line[i + 1] == '"') {
          buffer.write('"');
          i++;
        } else {
          inQuotes = false;
        }
      } else {
        buffer.write(ch);
      }
    } else if (ch == '"') {
      inQuotes = true;
    } else if (ch == delimiter) {
      cells.add(buffer.toString());
      buffer.clear();
    } else {
      buffer.write(ch);
    }
  }
  cells.add(buffer.toString());
  return cells;
}

String? _parseDate(String value) {
  final v = value.trim();
  final iso = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(v);
  if (iso != null) return '${iso[1]}-${iso[2]}-${iso[3]}';
  final dmy = RegExp(r'^(\d{1,2})[/-](\d{1,2})[/-](\d{4})').firstMatch(v);
  if (dmy != null) {
    final d = dmy[1]!.padLeft(2, '0');
    final m = dmy[2]!.padLeft(2, '0');
    return '${dmy[3]}-$m-$d';
  }
  return null;
}

int? _parseAmount(String value) {
  var v = value.toLowerCase().replaceAll('rp', '').replaceAll(' ', '').trim();
  if (v.isEmpty) return null;
  final negative = v.startsWith('-');
  v = v.replaceAll('-', '');
  // 50.000 / 50,000 ribuan; 50000 polos; desimal ,00 dibuang.
  if (RegExp(r'^\d{1,3}([.,]\d{3})+([.,]00)?$').hasMatch(v)) {
    v = v.replaceAll(RegExp(r'[.,]00$'), '').replaceAll(RegExp(r'[.,]'), '');
  } else {
    v = v
        .replaceAll(RegExp(r'[.,]\d{1,2}$'), '')
        .replaceAll(RegExp(r'[.,]'), '');
  }
  final parsed = int.tryParse(v);
  if (parsed == null) return null;
  return negative ? -parsed : parsed;
}
