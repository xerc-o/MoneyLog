import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../core/default_categories.dart';
import '../models/category_model.dart';
import '../models/profile_model.dart';
import '../models/protected_fund_model.dart';
import '../models/quick_amount_model.dart';
import '../models/transaction_model.dart';
import '../models/wishlist_model.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();
  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, 'moneylog.db');
    _db = await openDatabase(
      fullPath,
      version: 4,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await _createSchema(db);
        await _seedInitialData(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createQuickAmountsTable(db);
          final batch = db.batch();
          _seedDefaultQuickAmounts(batch);
          await batch.commit(noResult: true);
        }
        if (oldVersion < 3) {
          await _migrateToTwoWallets(db);
        }
        if (oldVersion < 4) {
          await _migrateToCustomization(db);
        }
      },
    );
    return _db!;
  }

  Future<void> _createSchema(Database db) async {
    await db.execute('''
      CREATE TABLE profile (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        name TEXT NOT NULL,
        opening_balance INTEGER NOT NULL DEFAULT 0,
        opening_dana_simpan INTEGER NOT NULL DEFAULT 0,
        opening_dompet_harian INTEGER NOT NULL DEFAULT 0,
        hide_dana_simpan INTEGER NOT NULL DEFAULT 1,
        hide_dompet_harian INTEGER NOT NULL DEFAULT 1,
        default_wallet TEXT NOT NULL DEFAULT 'daily',
        default_tx_type TEXT NOT NULL DEFAULT 'expense',
        avatar_color TEXT NOT NULL DEFAULT '#280155',
        onboarding_done INTEGER NOT NULL DEFAULT 0,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE categories (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL CHECK (type IN ('income', 'expense')),
        icon_key TEXT NOT NULL,
        color_hex TEXT NOT NULL,
        is_default INTEGER NOT NULL DEFAULT 0,
        is_archived INTEGER NOT NULL DEFAULT 0,
        sort_order INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY,
        type TEXT NOT NULL CHECK (type IN ('income', 'expense')),
        amount INTEGER NOT NULL CHECK (amount > 0),
        category_id TEXT NOT NULL,
        date TEXT NOT NULL,
        note TEXT NOT NULL DEFAULT '',
        wallet TEXT NOT NULL DEFAULT 'daily' CHECK (wallet IN ('daily', 'savings')),
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (category_id) REFERENCES categories(id)
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_transactions_date ON transactions(date DESC, created_at DESC)
    ''');

    await db.execute('''
      CREATE TABLE wishlists (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        target_amount INTEGER NOT NULL CHECK (target_amount > 0),
        saved_amount INTEGER NOT NULL DEFAULT 0 CHECK (saved_amount >= 0),
        priority INTEGER NOT NULL DEFAULT 2 CHECK (priority IN (1, 2, 3)),
        target_date TEXT,
        icon_key TEXT NOT NULL DEFAULT 'star',
        color_hex TEXT NOT NULL DEFAULT '#280155',
        note TEXT NOT NULL DEFAULT '',
        is_achieved INTEGER NOT NULL DEFAULT 0,
        achieved_at TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE protected_funds (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        min_amount INTEGER NOT NULL CHECK (min_amount >= 0),
        color_hex TEXT NOT NULL DEFAULT '#280155',
        icon_key TEXT NOT NULL DEFAULT 'shield',
        note TEXT NOT NULL DEFAULT '',
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await _createQuickAmountsTable(db);
  }

  Future<void> _createQuickAmountsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS quick_amounts (
        id TEXT PRIMARY KEY,
        amount INTEGER NOT NULL CHECK (amount > 0),
        sort_order INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');
  }

  void _seedDefaultQuickAmounts(Batch batch) {
    final now = DateTime.now().toIso8601String();
    const defaults = [10000, 15000, 20000, 50000, 100000];
    for (var i = 0; i < defaults.length; i++) {
      batch.insert(
        'quick_amounts',
        QuickAmountModel(
          id: 'qa-default-${defaults[i]}',
          amount: defaults[i],
          sortOrder: i + 1,
          createdAt: now,
        ).toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  Future<void> _seedInitialData(Database db) async {
    final now = DateTime.now().toIso8601String();
    final batch = db.batch();

    batch.insert(
      'profile',
      ProfileModel(
        name: 'Saya',
        avatarColor: '#280155',
        onboardingDone: false,
        updatedAt: now,
      ).toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    for (final cat in buildDefaultCategories()) {
      batch.insert(
        'categories',
        cat.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }

    _seedDefaultQuickAmounts(batch);

    await batch.commit(noResult: true);
  }

  // --- Profile ---
  Future<ProfileModel> getProfile() async {
    final db = await database;
    final rows = await db.query('profile', where: 'id = 1', limit: 1);
    if (rows.isEmpty) {
      final fallback = ProfileModel(
        name: 'Saya',
        avatarColor: '#280155',
        onboardingDone: false,
        updatedAt: DateTime.now().toIso8601String(),
      );
      await db.insert('profile', fallback.toMap());
      return fallback;
    }
    return ProfileModel.fromMap(rows.first);
  }

  Future<void> saveProfile(ProfileModel profile) async {
    final db = await database;
    await db.insert(
      'profile',
      profile.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // --- Categories ---
  Future<List<CategoryModel>> getCategories({
    bool includeArchived = true,
  }) async {
    final db = await database;
    final rows = await db.query(
      'categories',
      where: includeArchived ? null : 'is_archived = 0',
      orderBy: 'type ASC, sort_order ASC, name ASC',
    );
    return rows.map(CategoryModel.fromMap).toList();
  }

  Future<void> upsertCategory(CategoryModel category) async {
    final db = await database;
    await db.insert(
      'categories',
      category.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Jika kategori sudah pernah dipakai di transaksi, arsipkan saja agar histori tetap aman.
  Future<bool> deleteOrArchiveCategory(String id) async {
    final db = await database;
    final used = Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM transactions WHERE category_id = ?',
            [id],
          ),
        ) ??
        0;
    if (used > 0) {
      await db.update(
        'categories',
        {'is_archived': 1},
        where: 'id = ?',
        whereArgs: [id],
      );
      return true; // diarsipkan
    }
    await db.delete('categories', where: 'id = ?', whereArgs: [id]);
    return false; // dihapus permanen
  }

  // --- Transactions ---
  Future<List<TransactionModel>> getTransactions() async {
    final db = await database;
    final rows = await db.query(
      'transactions',
      orderBy: 'date DESC, created_at DESC',
    );
    return rows.map(TransactionModel.fromMap).toList();
  }

  Future<void> upsertTransaction(TransactionModel tx) async {
    final db = await database;
    await db.insert(
      'transactions',
      tx.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteTransaction(String id) async {
    final db = await database;
    await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  // --- Wishlists ---
  Future<List<WishlistModel>> getWishlists() async {
    final db = await database;
    final rows = await db.query(
      'wishlists',
      orderBy: 'is_achieved ASC, priority ASC, updated_at DESC',
    );
    return rows.map(WishlistModel.fromMap).toList();
  }

  Future<void> upsertWishlist(WishlistModel item) async {
    final db = await database;
    await db.insert(
      'wishlists',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteWishlist(String id) async {
    final db = await database;
    await db.delete('wishlists', where: 'id = ?', whereArgs: [id]);
  }

  // --- Protected Funds (Dana Minimal Tabungan) ---
  Future<List<ProtectedFundModel>> getProtectedFunds() async {
    final db = await database;
    final rows = await db.query(
      'protected_funds',
      orderBy: 'is_active DESC, min_amount DESC, name ASC',
    );
    return rows.map(ProtectedFundModel.fromMap).toList();
  }

  Future<void> upsertProtectedFund(ProtectedFundModel item) async {
    final db = await database;
    await db.insert(
      'protected_funds',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteProtectedFund(String id) async {
    final db = await database;
    await db.delete('protected_funds', where: 'id = ?', whereArgs: [id]);
  }

  // --- Quick Amounts (Nominal Cepat) ---
  Future<List<QuickAmountModel>> getQuickAmounts() async {
    final db = await database;
    final rows = await db.query(
      'quick_amounts',
      orderBy: 'sort_order ASC, amount ASC',
    );
    return rows.map(QuickAmountModel.fromMap).toList();
  }

  Future<void> upsertQuickAmount(QuickAmountModel item) async {
    final db = await database;
    await db.insert(
      'quick_amounts',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteQuickAmount(String id) async {
    final db = await database;
    await db.delete('quick_amounts', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> resetQuickAmountsToDefault() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('quick_amounts');
      final batch = txn.batch();
      _seedDefaultQuickAmounts(batch);
      await batch.commit(noResult: true);
    });
  }

  /// v2 -> v3: skema lama (saldo awal + dana terkunci + wishlist)
  /// dipetakan ke Dana Simpan + Dompet Harian tanpa mengubah total
  /// saldo awal. Dompet Harian hasil migrasi = "saldo aman" lama,
  /// Dana Simpan = dana terkunci lama (setoran wishlist sudah
  /// terpotong dari Dana Simpan pada skema baru).
  Future<void> _migrateToTwoWallets(Database db) async {
    await db.execute(
      'ALTER TABLE profile ADD COLUMN opening_dana_simpan INTEGER NOT NULL DEFAULT 0',
    );
    await db.execute(
      'ALTER TABLE profile ADD COLUMN opening_dompet_harian INTEGER NOT NULL DEFAULT 0',
    );
    await db.execute(
      'ALTER TABLE profile ADD COLUMN hide_dana_simpan INTEGER NOT NULL DEFAULT 1',
    );
    await db.execute(
      'ALTER TABLE profile ADD COLUMN hide_dompet_harian INTEGER NOT NULL DEFAULT 1',
    );
    await db.execute(
      "ALTER TABLE transactions ADD COLUMN wallet TEXT NOT NULL DEFAULT 'daily'",
    );

    final profileRows = await db.query('profile', where: 'id = 1', limit: 1);
    if (profileRows.isNotEmpty) {
      final opening = (profileRows.first['opening_balance'] as int?) ?? 0;
      final protectedSum = Sqflite.firstIntValue(
            await db.rawQuery(
              'SELECT COALESCE(SUM(min_amount), 0) FROM protected_funds WHERE is_active = 1',
            ),
          ) ??
          0;
      final wishlistSum = Sqflite.firstIntValue(
            await db.rawQuery(
              'SELECT COALESCE(SUM(saved_amount), 0) FROM wishlists',
            ),
          ) ??
          0;
      await db.update(
          'profile',
          {
            'opening_dana_simpan': protectedSum + wishlistSum,
            'opening_dompet_harian': opening - protectedSum - wishlistSum,
          },
          where: 'id = 1');
    }

    // Kategori bawaan baru (Refreshing, Tak terduga) untuk pengguna lama.
    final batch = db.batch();
    for (final cat in buildDefaultCategories()) {
      batch.insert(
        'categories',
        cat.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    // Lainnya selalu paling akhir.
    batch.rawUpdate(
      "UPDATE categories SET sort_order = 99 WHERE id IN ('sys-lainnya-keluar', 'sys-lainnya-masuk')",
    );
    await batch.commit(noResult: true);
  }

  /// v3 -> v4: penyesuaian kantong & jenis transaksi default.
  /// Data lama tetap utuh, kolom baru terisi default aman.
  Future<void> _migrateToCustomization(Database db) async {
    await _addColumnIfMissing(
      db,
      'profile',
      'default_wallet',
      "TEXT NOT NULL DEFAULT 'daily'",
    );
    await _addColumnIfMissing(
      db,
      'profile',
      'default_tx_type',
      "TEXT NOT NULL DEFAULT 'expense'",
    );
  }

  Future<void> _addColumnIfMissing(
    Database db,
    String table,
    String column,
    String definition,
  ) async {
    final cols = await db.rawQuery('PRAGMA table_info($table)');
    final exists = cols.any((c) => c['name'] == column);
    if (!exists) {
      await db.execute('ALTER TABLE $table ADD COLUMN $column $definition');
    }
  }

  // --- Backup / restore antar perangkat ---
  static const List<String> backupTables = [
    'profile',
    'categories',
    'transactions',
    'wishlists',
    'protected_funds',
    'quick_amounts',
  ];

  Future<Map<String, List<Map<String, Object?>>>> exportAllTables() async {
    final db = await database;
    final result = <String, List<Map<String, Object?>>>{};
    for (final table in backupTables) {
      result[table] = await db.query(table);
    }
    return result;
  }

  /// Ganti seluruh isi database dengan isi backup (satu transaksi).
  Future<void> importAllTables(
    Map<String, List<Map<String, Object?>>> tables,
  ) async {
    final db = await database;
    await db.transaction((txn) async {
      // Urutan hapus: anak dulu agar foreign key aman.
      for (final table in backupTables.reversed) {
        await txn.delete(table);
      }
      for (final table in backupTables) {
        // Hanya kolom yang dikenal skema saat ini yang dimasukkan:
        // backup lama (kolom lebih sedikit) terisi default, backup
        // dari versi lebih baru tidak membuat impor gagal.
        final cols = await txn.rawQuery('PRAGMA table_info($table)');
        final known = cols.map((c) => c['name'] as String).toSet();
        for (final row in tables[table] ?? const <Map<String, Object?>>[]) {
          final filtered = Map<String, Object?>.fromEntries(
            row.entries.where((e) => known.contains(e.key)),
          );
          if (filtered.isEmpty) continue;
          await txn.insert(
            table,
            filtered,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }
    });
  }

  // --- Reset semua data lokal ---
  Future<void> resetAllData() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('transactions');
      await txn.delete('wishlists');
      await txn.delete('protected_funds');
      await txn.delete('quick_amounts');
      await txn.delete('categories');
      await txn.delete('profile');
    });
    await _seedInitialData(db);
  }
}
