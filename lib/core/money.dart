import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class Money {
  Money._();

  static final NumberFormat _decimal = NumberFormat('#,##0', 'id_ID');

  static String format(int amount, {bool withSymbol = true}) {
    final negative = amount < 0;
    final abs = amount.abs();
    final formatted = _decimal.format(abs).replaceAll(',', '.');
    final prefix = negative ? '-' : '';
    return withSymbol ? '${prefix}Rp $formatted' : '$prefix$formatted';
  }

  /// Samarkan saldo seperti mobile banking, mis. `Rp ••••••`.
  static String formatMasked(int amount, {required bool hidden}) =>
      hidden ? 'Rp ••••••' : format(amount);

  static String formatSigned(int amount, {required bool isIncome}) {
    final sign = isIncome ? '+' : '-';
    return '$sign${format(amount.abs())}';
  }

  static String formatCompact(int amount) {
    final negative = amount < 0;
    final abs = amount.abs();
    final prefix = negative ? '-Rp ' : 'Rp ';
    if (abs >= 1000000000) {
      final v = (abs / 1000000000).toStringAsFixed(1).replaceAll('.0', '');
      return '$prefix${v.replaceAll('.', ',')}M';
    }
    if (abs >= 1000000) {
      final v = (abs / 1000000).toStringAsFixed(1).replaceAll('.0', '');
      return '$prefix${v.replaceAll('.', ',')}jt';
    }
    if (abs >= 1000) {
      final v = (abs / 1000)
          .toStringAsFixed(abs >= 10000 ? 0 : 1)
          .replaceAll('.0', '');
      return '$prefix${v.replaceAll('.', ',')}rb';
    }
    return '$prefix$abs';
  }

  static String formatShortPreset(int amount) {
    final abs = amount.abs();
    if (abs >= 1000000000 && abs % 100000000 == 0) {
      final v = (abs / 1000000000).toStringAsFixed(1).replaceAll('.0', '');
      return '${v.replaceAll('.', ',')}M';
    }
    if (abs >= 1000000 && abs % 100000 == 0) {
      final v = (abs / 1000000).toStringAsFixed(1).replaceAll('.0', '');
      return '${v.replaceAll('.', ',')}jt';
    }
    if (abs >= 1000 && abs % 100 == 0) {
      final v = (abs / 1000).toStringAsFixed(abs % 1000 == 0 ? 0 : 1);
      return '${v.replaceAll('.', ',')}rb';
    }
    return format(abs, withSymbol: false);
  }

  static int parse(String raw) {
    final digitsOnly = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.isEmpty) return 0;
    return int.tryParse(digitsOnly) ?? 0;
  }

  static String toIsoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DateTime parseIsoDate(String iso) {
    final parts = iso.split('-');
    if (parts.length == 3) {
      final y = int.tryParse(parts[0]) ?? DateTime.now().year;
      final m = int.tryParse(parts[1]) ?? 1;
      final d = int.tryParse(parts[2]) ?? 1;
      return DateTime(y, m, d);
    }
    return DateTime.tryParse(iso) ?? DateTime.now();
  }

  static String formatTanggal(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = today.difference(target).inDays;
    if (diff == 0) return 'Hari ini, ${formatTanggalSingkat(date)}';
    if (diff == 1) return 'Kemarin, ${formatTanggalSingkat(date)}';
    return formatTanggalLengkap(date);
  }

  static String formatTanggalSingkat(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  static String formatTanggalLengkap(DateTime date) {
    const days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    final dayName = days[date.weekday - 1];
    return '$dayName, ${formatTanggalSingkat(date)}';
  }

  static String formatBulanTahun(DateTime date) {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${months[date.month - 1]} ${date.year}';
  }
}

class RupiahInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }
    final amount = int.tryParse(digits);
    if (amount == null) return oldValue;
    final formatted = Money.format(amount, withSymbol: false);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
