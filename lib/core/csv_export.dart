import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/category_model.dart';
import '../models/transaction_model.dart';
import 'money.dart';

String _escapeCsv(String value) {
  final needsQuotes =
      value.contains(',') || value.contains('"') || value.contains('\n');
  if (!needsQuotes) return value;
  return '"${value.replaceAll('"', '""')}"';
}

String buildTransactionsCsv({
  required List<TransactionModel> transactions,
  required Map<String, CategoryModel> categoryMap,
}) {
  final buffer = StringBuffer();
  buffer.writeln('Tanggal,Jenis,Kategori,Sumber,Nominal (Rp),Catatan');
  for (final tx in transactions) {
    final categoryName = categoryMap[tx.categoryId]?.name ?? 'Kategori lama';
    final row = [
      tx.date,
      tx.type.label,
      categoryName,
      tx.wallet.label,
      tx.amount.toString(),
      tx.note.replaceAll('\r\n', ' ').replaceAll('\n', ' '),
    ].map(_escapeCsv).join(',');
    buffer.writeln(row);
  }
  return buffer.toString();
}

Future<String> exportAndShareTransactionsCsv({
  required List<TransactionModel> transactions,
  required Map<String, CategoryModel> categoryMap,
}) async {
  final csv = buildTransactionsCsv(
    transactions: transactions,
    categoryMap: categoryMap,
  );
  final dir = await getTemporaryDirectory();
  final stamp = Money.toIsoDate(DateTime.now());
  final fileName = 'moneylog-transaksi-$stamp.csv';
  final file = File('${dir.path}/$fileName');
  await file.writeAsString(csv, flush: true);

  await Share.shareXFiles([
    XFile(file.path, mimeType: 'text/csv'),
  ], text: 'Ekspor transaksi MoneyLog (${transactions.length} transaksi)');
  return fileName;
}
