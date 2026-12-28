import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:moneylog/core/backup.dart';
import 'package:moneylog/core/csv_export.dart';
import 'package:moneylog/core/enums.dart';
import 'package:moneylog/core/money.dart';
import 'package:moneylog/core/transaction_logic.dart';
import 'package:moneylog/models/category_model.dart';
import 'package:moneylog/models/transaction_model.dart';
import 'package:moneylog/models/wishlist_model.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  group('Money', () {
    test('format Rupiah, parsing, dan samarkan saldo', () {
      expect(Money.format(1250000), 'Rp 1.250.000');
      expect(Money.format(-50000), '-Rp 50.000');
      expect(Money.parse('Rp 250.000'), 250000);
      expect(Money.parse(''), 0);
      expect(Money.formatShortPreset(10000), '10rb');
      expect(Money.formatMasked(1500000, hidden: true), 'Rp ••••••');
      expect(Money.formatMasked(1500000, hidden: false), 'Rp 1.500.000');
    });
  });

  group('Dana Simpan & Dompet Harian', () {
    test(
      'total = Dana Simpan + Dompet Harian, wishlist ambil dari Dana Simpan',
      () {
        const now = '2026-12-27T00:00:00.000';
        final txs = [
          // Pengeluaran harian default: mengurangi Dompet Harian.
          TransactionModel(
            id: 't1',
            type: TransactionType.expense,
            amount: 200000,
            categoryId: 'sys-makan-jajan',
            date: '2026-12-10',
            createdAt: now,
            updatedAt: now,
          ),
          // Pengeluaran besar dari Dana Simpan.
          TransactionModel(
            id: 't2',
            type: TransactionType.expense,
            amount: 500000,
            categoryId: 'sys-lainnya-keluar',
            date: '2026-12-11',
            wallet: WalletType.savings,
            createdAt: now,
            updatedAt: now,
          ),
          // Pemasukan ke Dompet Harian.
          TransactionModel(
            id: 't3',
            type: TransactionType.income,
            amount: 100000,
            categoryId: 'sys-gaji',
            date: '2026-12-12',
            createdAt: now,
            updatedAt: now,
          ),
        ];
        final wishlists = [
          WishlistModel(
            id: 'w1',
            title: 'Laptop',
            targetAmount: 10000000,
            savedAmount: 300000,
            createdAt: now,
            updatedAt: now,
          ),
        ];

        final summary = computeBalanceSummary(
          openingDanaSimpan: 1500000,
          openingDompetHarian: 1500000,
          transactions: txs,
          wishlists: wishlists,
        );

        // Dana Simpan: 1.500.000 - 500.000 - 300.000 (wishlist) = 700.000
        expect(summary.danaSimpan, 700000);
        // Dompet Harian: 1.500.000 - 200.000 + 100.000 = 1.400.000
        expect(summary.dompetHarian, 1400000);
        expect(summary.totalBalance, 2100000);
        expect(summary.totalWishlistAllocated, 300000);
      },
    );
  });

  group('CSV export', () {
    test('header memuat Sumber dana dan escape koma', () {
      const now = '2026-12-27T00:00:00.000';
      final csv = buildTransactionsCsv(
        transactions: [
          TransactionModel(
            id: 't1',
            type: TransactionType.expense,
            amount: 50000,
            categoryId: 'sys-makan-jajan',
            date: '2026-12-20',
            note: 'Makan siang, es teh',
            createdAt: now,
            updatedAt: now,
          ),
        ],
        categoryMap: {
          'sys-makan-jajan': CategoryModel(
            id: 'sys-makan-jajan',
            name: 'Makan & jajan',
            type: TransactionType.expense,
            iconKey: 'restaurant',
            colorHex: '#280155',
            createdAt: now,
          ),
        },
      );

      final lines = csv.trim().split('\n');
      expect(lines.first, 'Tanggal,Jenis,Kategori,Sumber,Nominal (Rp),Catatan');
      expect(
        lines[1],
        '2026-12-20,Pengeluaran,Makan & jajan,Dompet Harian,50000,"Makan siang, es teh"',
      );
    });
  });

  group('Backup antar perangkat', () {
    test('round-trip JSON dan validasi format', () {
      final tables = <String, List<Map<String, Object?>>>{
        'profile': [
          {'id': 1, 'name': 'Saya'},
        ],
        'categories': [],
        'transactions': [
          {'id': 't1', 'amount': 50000, 'wallet': 'savings'},
        ],
        'wishlists': [],
        'protected_funds': [],
        'quick_amounts': [],
      };
      final parsed = parseBackupJson(buildBackupJson(tables));
      expect(parsed['profile']!.single['name'], 'Saya');
      expect(parsed['transactions']!.single['wallet'], 'savings');

      expect(() => parseBackupJson('{"format":"lain"}'), throwsFormatException);
      expect(() => parseBackupJson('bukan json'), throwsFormatException);
    });
  });
}
