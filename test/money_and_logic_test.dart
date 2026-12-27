import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:moneylog/core/csv_export.dart';
import 'package:moneylog/core/enums.dart';
import 'package:moneylog/core/money.dart';
import 'package:moneylog/core/transaction_logic.dart';
import 'package:moneylog/models/category_model.dart';
import 'package:moneylog/models/protected_fund_model.dart';
import 'package:moneylog/models/transaction_model.dart';
import 'package:moneylog/models/wishlist_model.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  group('Money', () {
    test('format Rupiah dan parsing angka', () {
      expect(Money.format(1250000), 'Rp 1.250.000');
      expect(Money.format(-50000), '-Rp 50.000');
      expect(Money.parse('Rp 250.000'), 250000);
      expect(Money.parse(''), 0);
      expect(Money.formatShortPreset(10000), '10rb');
      expect(Money.formatShortPreset(15000), '15rb');
      expect(Money.formatShortPreset(1500000), '1,5jt');
      expect(Money.formatShortPreset(2500), '2,5rb');
    });
  });

  group('BalanceSummary & Protected Savings', () {
    test('menghitung saldo total dan saldo aman dibelanjakan', () {
      final now = '2026-12-27T00:00:00.000';
      final txs = [
        TransactionModel(
          id: 't1',
          type: TransactionType.income,
          amount: 5000000,
          categoryId: 'sys-gaji',
          date: '2026-12-01',
          createdAt: now,
          updatedAt: now,
        ),
        TransactionModel(
          id: 't2',
          type: TransactionType.expense,
          amount: 1000000,
          categoryId: 'sys-makan-jajan',
          date: '2026-12-10',
          createdAt: now,
          updatedAt: now,
        ),
      ];
      final funds = [
        ProtectedFundModel(
          id: 'p1',
          name: 'Dana Darurat',
          minAmount: 2000000,
          isActive: true,
          createdAt: now,
          updatedAt: now,
        ),
        ProtectedFundModel(
          id: 'p2',
          name: 'Nonaktif',
          minAmount: 500000,
          isActive: false,
          createdAt: now,
          updatedAt: now,
        ),
      ];
      final wishlists = [
        WishlistModel(
          id: 'w1',
          title: 'Laptop',
          targetAmount: 10000000,
          savedAmount: 750000,
          createdAt: now,
          updatedAt: now,
        ),
        WishlistModel(
          id: 'w2',
          title: 'Sudah terbeli',
          targetAmount: 500000,
          savedAmount: 500000,
          isAchieved: true,
          createdAt: now,
          updatedAt: now,
        ),
      ];

      final summary = computeBalanceSummary(
        openingBalance: 1000000,
        transactions: txs,
        protectedFunds: funds,
        wishlists: wishlists,
      );

      expect(summary.totalBalance, 5000000);
      expect(summary.totalProtected, 2000000);
      expect(summary.totalWishlistAllocated, 750000);
      expect(summary.safeToSpend, 2250000);
      expect(summary.isDippingIntoProtected, isFalse);
    });
  });

  group('CSV export', () {
    test('menghasilkan header personal dan escape koma', () {
      final now = '2026-12-27T00:00:00.000';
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
            colorHex: '#EF6C00',
            createdAt: now,
          ),
        },
      );

      final lines = csv.trim().split('\n');
      expect(lines.first, 'Tanggal,Jenis,Kategori,Nominal (Rp),Catatan');
      expect(
        lines[1],
        '2026-12-20,Pengeluaran,Makan & jajan,50000,"Makan siang, es teh"',
      );
    });
  });
}
