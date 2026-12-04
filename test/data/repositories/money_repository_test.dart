import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naik_level/data/db/app_database.dart';
import 'package:naik_level/data/repositories/money_repository.dart';
import 'package:naik_level/data/repositories/xp_repository.dart';
import 'package:naik_level/domain/clock.dart';
import 'package:naik_level/domain/entities/money_category.dart';
import 'package:naik_level/domain/entities/wallet.dart';

void main() {
  late AppDatabase db;
  late MoneyRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = MoneyRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('getAllWallets', () {
    test('mengembalikan dompet default setelah seed', () async {
      // Database di-seed saat pembuatan, harus ada "Dompet Utama"
      final wallets = await repo.getAllWallets();

      expect(wallets, isNotEmpty);
      expect(wallets.any((w) => w.name == 'Dompet Utama'), isTrue);
      expect(wallets.first.currentBalance, 0);
    });
  });

  group('createTransaction', () {
    test('transaksi income, expense, dan transfer menghitung saldo dengan benar', () async {
      final wallets = await repo.getAllWallets();
      final walletId = wallets.firstWhere((w) => w.name == 'Dompet Utama').id;

      final categories = await repo.getAllCategories();
      final incomeCat = categories.firstWhere((c) => c.kind == TransactionKind.income);
      final expenseCat = categories.firstWhere((c) => c.kind == TransactionKind.expense);

      // 1. Income: +1.000.000
      await repo.createTransaction(
        kind: 'income',
        amount: 1000000,
        categoryId: incomeCat.id,
        walletId: walletId,
        occurredAt: DateTime(2026, 11, 1),
      );

      // 2. Expense: -200.000
      await repo.createTransaction(
        kind: 'expense',
        amount: 200000,
        categoryId: expenseCat.id,
        walletId: walletId,
        occurredAt: DateTime(2026, 11, 2),
      );

      var updatedWallets = await repo.getAllWallets();
      var wallet = updatedWallets.firstWhere((w) => w.id == walletId);
      expect(wallet.currentBalance, 800000);

      // 3. Transfer ke dompet baru: -300.000
      await db.into(db.wallets).insert(
            WalletsCompanion.insert(
              name: 'Tabungan',
              type: 'savings',
              icon: 'savings',
              initialBalance: const Value(0),
            ),
          );
      final walletsAfterInsert = await repo.getAllWallets();
      final otherWalletId = walletsAfterInsert.firstWhere((w) => w.name == 'Tabungan').id;

      await repo.createTransaction(
        kind: 'transfer',
        amount: 300000,
        categoryId: expenseCat.id, // Kategori biasanya diabaikan untuk transfer di UI tapi tetap diisi di DB
        walletId: walletId,
        toWalletId: otherWalletId,
        occurredAt: DateTime(2026, 11, 3),
      );

      updatedWallets = await repo.getAllWallets();
      wallet = updatedWallets.firstWhere((w) => w.id == walletId);
      final otherWallet = updatedWallets.firstWhere((w) => w.id == otherWalletId);

      expect(wallet.currentBalance, 500000); // 800rb - 300rb
      expect(otherWallet.currentBalance, 300000);
    });
  });

  group('deleteTransaction', () {
    test('menghapus transaksi memperbarui saldo kembali', () async {
      final wallets = await repo.getAllWallets();
      final walletId = wallets.firstWhere((w) => w.name == 'Dompet Utama').id;
      final categoryId = (await repo.getAllCategories()).first.id;

      final id = await repo.createTransaction(
        kind: 'expense',
        amount: 50000,
        categoryId: categoryId,
        walletId: walletId,
        occurredAt: DateTime(2026, 11, 1),
      );

      expect((await repo.getAllWallets()).firstWhere((w) => w.id == walletId).currentBalance, -50000);

      final deleted = await repo.deleteTransaction(id);
      expect(deleted, isTrue);
      expect((await repo.getAllWallets()).firstWhere((w) => w.id == walletId).currentBalance, 0);
    });
  });

  group('upsertBudget', () {
    test('memasukkan budget baru dan memperbarui yang sudah ada', () async {
      final catId = (await repo.getAllCategories()).first.id;
      const month = '2026-11';

      // Create
      final id1 = await repo.upsertBudget(categoryId: catId, month: month, limitAmount: 1000000);
      
      final actualBudgets = await db.select(db.budgets).get();
      expect(actualBudgets.single.limitAmount, 1000000);

      // Update
      final id2 = await repo.upsertBudget(categoryId: catId, month: month, limitAmount: 1500000);
      
      expect(id1, id2);
      final updatedBudgets = await db.select(db.budgets).get();
      expect(updatedBudgets.single.limitAmount, 1500000);
    });
  });

  group('getBudgetStatusForMonth', () {
    test('menghitung pengeluaran terhadap batas budget', () async {
      final categories = await repo.getAllCategories();
      final cat1 = categories.firstWhere((c) => c.kind == TransactionKind.expense);
      final walletId = (await repo.getAllWallets()).first.id;

      await repo.upsertBudget(categoryId: cat1.id, month: '2026-11', limitAmount: 500000);

      // Transaksi bulan yang sama
      await repo.createTransaction(
        kind: 'expense',
        amount: 200000,
        categoryId: cat1.id,
        walletId: walletId,
        occurredAt: DateTime(2026, 11, 5),
      );

      // Transaksi bulan berbeda (tidak boleh dihitung)
      await repo.createTransaction(
        kind: 'expense',
        amount: 100000,
        categoryId: cat1.id,
        walletId: walletId,
        occurredAt: DateTime(2026, 10, 31),
      );

      final status = await repo.getBudgetStatusForMonth('2026-11');
      expect(status, hasLength(1));
      expect(status.single.spent, 200000);
      expect(status.single.budget.limitAmount, 500000);
    });
  });

  group('getSpendingByCategory', () {
    test('mengelompokkan total pengeluaran per kategori', () async {
      final categories = await repo.getAllCategories();
      final expenses = categories.where((c) => c.kind == TransactionKind.expense).toList();
      final cat1 = expenses[0];
      final cat2 = expenses[1];
      final walletId = (await repo.getAllWallets()).first.id;

      await repo.createTransaction(
        kind: 'expense', amount: 50000, categoryId: cat1.id, walletId: walletId, occurredAt: DateTime(2026, 11, 1),
      );
      await repo.createTransaction(
        kind: 'expense', amount: 30000, categoryId: cat1.id, walletId: walletId, occurredAt: DateTime(2026, 11, 2),
      );
      await repo.createTransaction(
        kind: 'expense', amount: 100000, categoryId: cat2.id, walletId: walletId, occurredAt: DateTime(2026, 11, 3),
      );
      // Income tidak boleh masuk hitungan pengeluaran
      final incomeCat = categories.firstWhere((c) => c.kind == TransactionKind.income);
      await repo.createTransaction(
        kind: 'income', amount: 1000000, categoryId: incomeCat.id, walletId: walletId, occurredAt: DateTime(2026, 11, 4),
      );

      final spending = await repo.getSpendingByCategory('2026-11');
      
      expect(spending[cat1.id], 80000);
      expect(spending[cat2.id], 100000);
      expect(spending.containsKey(incomeCat.id), isFalse);
    });
  });

  group('updateTransaction', () {
    test('mengubah data transaksi dan saldo dompet ikut berubah', () async {
      final wallets = await repo.getAllWallets();
      final walletId = wallets.first.id;
      final categories = await repo.getAllCategories();
      final catId = categories.first.id;

      final txId = await repo.createTransaction(
        kind: 'expense',
        amount: 50000,
        categoryId: catId,
        walletId: walletId,
        occurredAt: DateTime(2026, 11, 1),
      );

      var updatedWallets = await repo.getAllWallets();
      expect(updatedWallets.first.currentBalance, -50000);

      await repo.updateTransaction(
        id: txId,
        kind: 'expense',
        amount: 20000,
        categoryId: catId,
        walletId: walletId,
        note: 'Update note',
        occurredAt: DateTime(2026, 11, 1),
      );

      updatedWallets = await repo.getAllWallets();
      expect(updatedWallets.first.currentBalance, -20000);

      final spending = await repo.getSpendingByCategory('2026-11');
      expect(spending[catId], 20000);
    });
  });

  group('getAllCategories', () {
    test('mengembalikan kategori yang sudah di-seed', () async {
      final categories = await repo.getAllCategories();
      expect(categories, isNotEmpty);
      expect(categories.any((c) => c.name == 'Makan & Minum'), isTrue);
    });
  });

  group('closeMonth', () {
    test('tutup bulan berhasil dan memberi status closed', () async {
      final isClosedBefore = await repo.isMonthClosed('2026-11');
      expect(isClosedBefore, isFalse);

      final catId = (await repo.getAllCategories()).first.id;
      await repo.upsertBudget(categoryId: catId, month: '2026-11', limitAmount: 500000);

      final xpRepo = XpRepository(db, clock: const SystemClock());
      final closed = await repo.closeMonth('2026-11', xpRepo: xpRepo);
      expect(closed, isTrue);

      final isClosedAfter = await repo.isMonthClosed('2026-11');
      expect(isClosedAfter, isTrue);

      // Coba tutup lagi, harus return false karena sudah ditutup
      final closedAgain = await repo.closeMonth('2026-11', xpRepo: xpRepo);
      expect(closedAgain, isFalse);
    });
  });

  group('wallet CRUD & hasTransactions', () {
    test('membuat, memperbarui, cek transaksi, dan menghapus dompet', () async {
      final walletId = await repo.createWallet(
        name: 'Bank Jago',
        type: WalletType.bank,
        icon: 'account_balance',
        initialBalance: 500000,
      );

      var wallets = await repo.getAllWallets();
      var wallet = wallets.firstWhere((w) => w.id == walletId);
      expect(wallet.name, 'Bank Jago');
      expect(wallet.type, WalletType.bank);
      expect(wallet.initialBalance, 500000);
      expect(wallet.currentBalance, 500000);

      // Update
      await repo.updateWallet(
        id: walletId,
        name: 'Bank Jago Utama',
        type: WalletType.bank,
        icon: 'account_balance',
        initialBalance: 600000,
      );
      wallets = await repo.getAllWallets();
      wallet = wallets.firstWhere((w) => w.id == walletId);
      expect(wallet.name, 'Bank Jago Utama');
      expect(wallet.currentBalance, 600000);

      // Check hasTransactions: belum ada
      var hasTx = await repo.hasTransactionsForWallet(walletId);
      expect(hasTx, isFalse);

      // Tambah transaksi ke dompet ini
      final categoryId = (await repo.getAllCategories()).first.id;
      final txId = await repo.createTransaction(
        kind: 'income',
        amount: 100000,
        categoryId: categoryId,
        walletId: walletId,
        occurredAt: DateTime.now(),
      );
      hasTx = await repo.hasTransactionsForWallet(walletId);
      expect(hasTx, isTrue);

      // Hapus transaksi lalu hapus dompet
      await repo.deleteTransaction(txId);
      final deleted = await repo.deleteWallet(walletId);
      expect(deleted, isTrue);
      wallets = await repo.getAllWallets();
      expect(wallets.any((w) => w.id == walletId), isFalse);
    });
  });

  group('category CRUD & hasTransactions', () {
    test('membuat, memperbarui, cek transaksi, dan menghapus kategori kustom', () async {
      final catId = await repo.createCategory(
        name: 'Kopi & Nongkrong',
        kind: TransactionKind.expense,
        icon: 'local_cafe',
      );

      var categories = await repo.getAllCategories();
      var category = categories.firstWhere((c) => c.id == catId);
      expect(category.name, 'Kopi & Nongkrong');
      expect(category.kind, TransactionKind.expense);
      expect(category.isCustom, isTrue);

      // Update
      await repo.updateCategory(
        id: catId,
        name: 'Ngopi Santai',
        kind: TransactionKind.expense,
        icon: 'local_cafe',
      );
      categories = await repo.getAllCategories();
      category = categories.firstWhere((c) => c.id == catId);
      expect(category.name, 'Ngopi Santai');

      // Check hasTransactions
      var hasTx = await repo.hasTransactionsForCategory(catId);
      expect(hasTx, isFalse);

      final walletId = (await repo.getAllWallets()).first.id;
      final txId = await repo.createTransaction(
        kind: 'expense',
        amount: 25000,
        categoryId: catId,
        walletId: walletId,
        occurredAt: DateTime.now(),
      );
      hasTx = await repo.hasTransactionsForCategory(catId);
      expect(hasTx, isTrue);

      // Coba hapus kategori bawaan (isCustom = false), harus gagal
      final defaultCatId = categories.firstWhere((c) => !c.isCustom).id;
      final defaultDeleted = await repo.deleteCategory(defaultCatId);
      expect(defaultDeleted, isFalse);

      // Hapus transaksi lalu hapus kategori kustom
      await repo.deleteTransaction(txId);
      final customDeleted = await repo.deleteCategory(catId);
      expect(customDeleted, isTrue);
      categories = await repo.getAllCategories();
      expect(categories.any((c) => c.id == catId), isFalse);
    });
  });

  group('getMonthlySpendingTrend', () {
    test('mengembalikan total pengeluaran per bulan untuk 6 bulan terakhir', () async {
      final walletId = (await repo.getAllWallets()).first.id;
      final categoryId = (await repo.getAllCategories()).first.id;

      final now = DateTime.now();
      // Bulan ini
      await repo.createTransaction(
        kind: 'expense',
        amount: 150000,
        categoryId: categoryId,
        walletId: walletId,
        occurredAt: DateTime(now.year, now.month, 5),
      );
      // Bulan lalu
      final lastMonth = DateTime(now.year, now.month - 1, 10);
      await repo.createTransaction(
        kind: 'expense',
        amount: 250000,
        categoryId: categoryId,
        walletId: walletId,
        occurredAt: lastMonth,
      );

      final trends = await repo.getMonthlySpendingTrend(months: 6);
      expect(trends, hasLength(6));

      final thisMonthKey = '${now.year}-${now.month.toString().padLeft(2, '0')}';
      final lastMonthKey = '${lastMonth.year}-${lastMonth.month.toString().padLeft(2, '0')}';

      expect(trends.firstWhere((t) => t.month == thisMonthKey).totalExpense, 150000);
      expect(trends.firstWhere((t) => t.month == lastMonthKey).totalExpense, 250000);
    });
  });
}