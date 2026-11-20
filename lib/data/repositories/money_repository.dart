import 'package:drift/drift.dart';
import 'package:naik_level/data/db/app_database.dart';
import 'package:naik_level/data/repositories/xp_repository.dart';
import 'package:naik_level/domain/clock.dart';
import 'package:naik_level/domain/entities/budget.dart';
import 'package:naik_level/domain/entities/money_category.dart';
import 'package:naik_level/domain/entities/money_transaction.dart';
import 'package:naik_level/domain/entities/monthly_spending.dart';
import 'package:naik_level/domain/entities/stat_key.dart';
import 'package:naik_level/domain/entities/wallet.dart';
import 'package:naik_level/domain/entities/xp_source_type.dart';

/// Akses lapisan data: transaksi, dompet, kategori, budget (PRD F8).
class MoneyRepository {
  MoneyRepository(this._db);

  final AppDatabase _db;

  /// Semua dompet pengguna.
  Future<List<Wallet>> getAllWallets() async {
    final rows = await _db.select(_db.wallets).get();
    return [
      for (final row in rows)
        Wallet(
          id: row.id,
          name: row.name,
          type: _parseWalletType(row.type),
          initialBalance: row.initialBalance,
          icon: row.icon,
          currentBalance: await _calculateWalletBalance(row.id),
        ),
    ];
  }

  /// Buat dompet baru (PRD F8-AC2).
  Future<int> createWallet({
    required String name,
    required WalletType type,
    required String icon,
    int initialBalance = 0,
  }) async {
    return _db.into(_db.wallets).insert(
          WalletsCompanion.insert(
            name: name,
            type: type.name,
            icon: icon,
            initialBalance: Value(initialBalance),
          ),
        );
  }

  /// Update dompet (PRD F8-AC2).
  Future<void> updateWallet({
    required int id,
    required String name,
    required WalletType type,
    required String icon,
    required int initialBalance,
  }) async {
    await (_db.update(_db.wallets)..where((w) => w.id.equals(id))).write(
      WalletsCompanion(
        name: Value(name),
        type: Value(type.name),
        icon: Value(icon),
        initialBalance: Value(initialBalance),
      ),
    );
  }

  /// Hapus dompet (PRD F8-AC2).
  Future<bool> deleteWallet(int id) async {
    final count = await (_db.delete(_db.wallets)..where((w) => w.id.equals(id))).go();
    return count > 0;
  }

  /// Buat kategori uang custom (PRD F8-AC3).
  Future<int> createCategory({
    required String name,
    required TransactionKind kind,
    required String icon,
  }) async {
    return _db.into(_db.moneyCategories).insert(
          MoneyCategoriesCompanion.insert(
            name: name,
            kind: kind.name,
            icon: icon,
            isCustom: const Value(true),
          ),
        );
  }

  /// Update kategori uang custom (PRD F8-AC3).
  Future<void> updateCategory({
    required int id,
    required String name,
    required TransactionKind kind,
    required String icon,
  }) async {
    await (_db.update(_db.moneyCategories)..where((c) => c.id.equals(id))).write(
      MoneyCategoriesCompanion(
        name: Value(name),
        kind: Value(kind.name),
        icon: Value(icon),
      ),
    );
  }

  /// Hapus kategori kustom (PRD F8-AC3). Kategori bawaan tidak boleh dihapus.
  Future<bool> deleteCategory(int id) async {
    final count = await (_db.delete(_db.moneyCategories)
          ..where((c) => c.id.equals(id) & c.isCustom.equals(true)))
        .go();
    return count > 0;
  }

  /// Cek apakah ada transaksi yang menggunakan dompet ini.
  Future<bool> hasTransactionsForWallet(int walletId) async {
    final rows = await (_db.select(_db.transactions)
          ..where((t) => t.walletId.equals(walletId) | t.toWalletId.equals(walletId))
          ..limit(1))
        .get();
    return rows.isNotEmpty;
  }

  /// Cek apakah ada transaksi yang menggunakan kategori ini.
  Future<bool> hasTransactionsForCategory(int categoryId) async {
    final rows = await (_db.select(_db.transactions)
          ..where((t) => t.categoryId.equals(categoryId))
          ..limit(1))
        .get();
    return rows.isNotEmpty;
  }

  /// Saldo dompet = initialBalance + sum(income) - sum(expense) + sum(transfer in) - sum(transfer out).
  Future<int> _calculateWalletBalance(int walletId) async {
    final walletRow = await (_db.select(_db.wallets)
          ..where((w) => w.id.equals(walletId)))
        .getSingleOrNull();

    if (walletRow == null) return 0;

    int balance = walletRow.initialBalance;

    // Sum income untuk dompet ini
    final incomeSum = _db.transactions.amount.sum();
    final incomeVal = await (_db.selectOnly(_db.transactions)
          ..addColumns([incomeSum])
          ..where(_db.transactions.walletId.equals(walletId) &
              _db.transactions.kind.equals('income')))
        .map((row) => row.read(incomeSum) ?? 0)
        .getSingleOrNull() ??
        0;
    balance += incomeVal;

    // Sum expense untuk dompet ini
    final expenseSum = _db.transactions.amount.sum();
    final expenseVal = await (_db.selectOnly(_db.transactions)
          ..addColumns([expenseSum])
          ..where(_db.transactions.walletId.equals(walletId) &
              _db.transactions.kind.equals('expense')))
        .map((row) => row.read(expenseSum) ?? 0)
        .getSingleOrNull() ??
        0;
    balance -= expenseVal;

    // Sum transfer out (dari dompet ini)
    final transferOutSum = _db.transactions.amount.sum();
    final transferOutVal = await (_db.selectOnly(_db.transactions)
          ..addColumns([transferOutSum])
          ..where(_db.transactions.walletId.equals(walletId) &
              _db.transactions.kind.equals('transfer')))
        .map((row) => row.read(transferOutSum) ?? 0)
        .getSingleOrNull() ??
        0;
    balance -= transferOutVal;

    // Sum transfer in (ke dompet ini)
    final transferInSum = _db.transactions.amount.sum();
    final transferInVal = await (_db.selectOnly(_db.transactions)
          ..addColumns([transferInSum])
          ..where(_db.transactions.toWalletId.equals(walletId) &
              _db.transactions.kind.equals('transfer')))
        .map((row) => row.read(transferInSum) ?? 0)
        .getSingleOrNull() ??
        0;
    balance += transferInVal;

    return balance;
  }

  /// Catat transaksi baru.
  Future<int> createTransaction({
    required String kind,
    required int amount,
    required int categoryId,
    required int walletId,
    int? toWalletId,
    String? note,
    required DateTime occurredAt,
  }) async {
    return _db.into(_db.transactions).insert(
      TransactionsCompanion.insert(
        kind: kind,
        amount: amount,
        categoryId: categoryId,
        walletId: walletId,
        toWalletId: Value(toWalletId),
        note: Value(note),
        occurredAt: occurredAt,
        createdAt: DateTime.now().toUtc(),
      ),
    );
  }

  /// Hapus transaksi (PRD F8-AC7).
  Future<bool> deleteTransaction(int id) async {
    final count = await (_db.delete(_db.transactions)
          ..where((t) => t.id.equals(id)))
        .go();
    return count > 0;
  }

  /// Riwayat transaksi bulan tertentu.
  Stream<List<MoneyTransaction>> watchTransactionsByMonth(String month) {
    final year = int.parse(month.split('-')[0]);
    final monthNum = int.parse(month.split('-')[1]);

    final query = _db.select(_db.transactions)
      ..where((t) =>
          t.occurredAt.year.equals(year) &
          t.occurredAt.month.equals(monthNum))
      ..orderBy([(t) => OrderingTerm(expression: t.occurredAt, mode: OrderingMode.desc)]);

    return query.map((row) => _toDomainTransaction(row)).watch();
  }

  /// Dapatkan tren pengeluaran per bulan (N bulan terakhir).
  Future<List<MonthlySpending>> getMonthlySpendingTrend({int months = 6, Clock? clock}) async {
    final effectiveClock = clock ?? const SystemClock();
    final rows = await _db.select(_db.transactions).get();
    final totals = <String, int>{};
    for (final tx in rows) {
      if (tx.kind != 'expense') continue;
      final m = '${tx.occurredAt.year}-${tx.occurredAt.month.toString().padLeft(2, '0')}';
      totals[m] = (totals[m] ?? 0) + tx.amount;
    }
    final now = effectiveClock.now();
    final result = <MonthlySpending>[];
    for (var i = months - 1; i >= 0; i--) {
      final d = DateTime(now.year, now.month - i, 1);
      final key = '${d.year}-${d.month.toString().padLeft(2, '0')}';
      result.add(MonthlySpending(month: key, totalExpense: totals[key] ?? 0));
    }
    return result;
  }

  /// Semua kategori uang.
  Future<List<MoneyCategory>> getAllCategories() async {
    final rows = await _db.select(_db.moneyCategories).get();
    return [
      for (final row in rows)
        MoneyCategory(
          id: row.id,
          name: row.name,
          kind: _parseTransactionKind(row.kind),
          icon: row.icon,
          isCustom: row.isCustom,
        ),
    ];
  }

  /// Budget bulanan per kategori.
  Future<List<BudgetStatus>> getBudgetStatusForMonth(String month) async {
    final year = int.parse(month.split('-')[0]);
    final monthNum = int.parse(month.split('-')[1]);

    final budgets = await (_db.select(_db.budgets)
          ..where((b) => b.month.equals(month)))
        .get();

    final result = <BudgetStatus>[];
    for (final budget in budgets) {
      final category = await (_db.select(_db.moneyCategories)
            ..where((c) => c.id.equals(budget.categoryId)))
          .getSingleOrNull();

      if (category == null) continue;

      // Sum spending for this category in this month
      final spentSum = _db.transactions.amount.sum();
      final spent = await (_db.selectOnly(_db.transactions)
            ..addColumns([spentSum])
            ..where(_db.transactions.categoryId.equals(budget.categoryId) &
                _db.transactions.occurredAt.year.equals(year) &
                _db.transactions.occurredAt.month.equals(monthNum)))
          .map((row) => row.read(spentSum) ?? 0)
          .getSingleOrNull() ??
          0;

      result.add(
        BudgetStatus(
          budget: Budget(
            id: budget.id,
            categoryId: budget.categoryId,
            month: budget.month,
            limitAmount: budget.limitAmount,
          ),
          spent: spent,
          categoryName: category.name,
        ),
      );
    }
    return result;
  }

  /// Simpan atau perbarui budget bulanan (PRD F8-AC4).
  Future<int> upsertBudget({
    required int categoryId,
    required String month,
    required int limitAmount,
  }) async {
    final existing = await (_db.select(_db.budgets)
          ..where((b) => b.categoryId.equals(categoryId) & b.month.equals(month)))
        .getSingleOrNull();

    if (existing != null) {
      await (_db.update(_db.budgets)
            ..where((b) => b.id.equals(existing.id)))
          .write(BudgetsCompanion(limitAmount: Value(limitAmount)));
      return existing.id;
    }

    return _db.into(_db.budgets).insert(
      BudgetsCompanion.insert(
        categoryId: categoryId,
        month: month,
        limitAmount: limitAmount,
      ),
    );
  }

  /// Hapus budget (PRD F8-AC4).
  Future<bool> deleteBudget(int id) async {
    final count = await (_db.delete(_db.budgets)
          ..where((b) => b.id.equals(id)))
        .go();
    return count > 0;
  }

  /// Total pengeluaran per kategori dalam satu bulan (untuk grafik donut).
  Future<Map<int, int>> getSpendingByCategory(String month) async {
    final year = int.parse(month.split('-')[0]);
    final monthNum = int.parse(month.split('-')[1]);

    final transactions = await _db.select(_db.transactions).get();
    final Map<int, int> spending = {};
    for (final tx in transactions) {
      if (tx.kind != 'expense') continue;
      if (tx.occurredAt.year != year || tx.occurredAt.month != monthNum) continue;
      spending[tx.categoryId] = (spending[tx.categoryId] ?? 0) + tx.amount;
    }
    return spending;
  }

  /// Cek apakah bulan ini sudah ditutup (PRD 7.6).
  Future<bool> isMonthClosed(String month) async {
    final row = await (_db.select(_db.settings)
          ..where((s) => s.key.equals('money_closed_$month')))
        .getSingleOrNull();
    return row?.value == 'true';
  }

  Future<void> updateTransaction({
    required int id,
    required String kind,
    required int amount,
    required int categoryId,
    required int walletId,
    int? toWalletId,
    String? note,
    required DateTime occurredAt,
  }) async {
    await (_db.update(_db.transactions)..where((t) => t.id.equals(id))).write(
      TransactionsCompanion(
        kind: Value(kind),
        amount: Value(amount),
        categoryId: Value(categoryId),
        walletId: Value(walletId),
        toWalletId: Value(toWalletId),
        note: Value(note),
        occurredAt: Value(occurredAt),
      ),
    );
  }


  /// Tutup bulan dan berikan bonus +100 XP WLT jika di bawah budget total (PRD F8-AC8).
  Future<bool> closeMonth(String month, {required XpRepository xpRepo}) async {
    if (await isMonthClosed(month)) return false;

    final budgets = await getBudgetStatusForMonth(month);
    if (budgets.isEmpty) return false;

    final totalLimit = budgets.fold<int>(0, (sum, b) => sum + b.budget.limitAmount);
    final totalSpent = budgets.fold<int>(0, (sum, b) => sum + b.spent);

    if (totalSpent <= totalLimit && totalLimit > 0) {
      final now = DateTime.now();
      // Bonus akhir bulan TIDAK kena daily cap (PRD 7.6-283)
      await xpRepo.award(
        stat: StatKey.wlt,
        amount: 100,
        sourceType: XpSourceType.achievement, // Pakai achievement agar tidak kena cap (atau buat source baru)
        occurredAt: now,
      );
    }

    await _db.into(_db.settings).insertOnConflictUpdate(
          SettingsCompanion.insert(
            key: 'money_closed_$month',
            value: 'true',
          ),
        );
    return true;
  }

  // Helpers
  WalletType _parseWalletType(String type) {
    return switch (type) {
      'cash' => WalletType.cash,
      'bank' => WalletType.bank,
      'ewallet' => WalletType.ewallet,
      'savings' => WalletType.savings,
      _ => WalletType.cash,
    };
  }

  TransactionKind _parseTransactionKind(String kind) {
    return switch (kind) {
      'income' => TransactionKind.income,
      'expense' => TransactionKind.expense,
      'transfer' => TransactionKind.transfer,
      _ => TransactionKind.expense,
    };
  }

  MoneyTransaction _toDomainTransaction(MoneyTransactionRow row) {
    return MoneyTransaction(
      id: row.id,
      kind: _parseTransactionKind(row.kind),
      amount: row.amount,
      categoryId: row.categoryId,
      walletId: row.walletId,
      toWalletId: row.toWalletId,
      note: row.note,
      occurredAt: row.occurredAt,
    );
  }
}
