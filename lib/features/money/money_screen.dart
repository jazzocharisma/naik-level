import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:naik_level/app/providers.dart';
import 'package:naik_level/core/game_config.dart';
import 'package:naik_level/core/theme/money_icons.dart';
import 'package:naik_level/core/theme/pixel_colors.dart';
import 'package:naik_level/core/utils/currency_formatter.dart';
import 'package:naik_level/core/widgets/pixel_button.dart';
import 'package:naik_level/core/widgets/pixel_panel.dart';
import 'package:naik_level/core/widgets/pixel_text_field.dart';
import 'package:naik_level/data/repositories/money_repository.dart';
import 'package:naik_level/data/repositories/money_repository_provider.dart';
import 'package:naik_level/data/repositories/xp_repository_provider.dart';
import 'package:naik_level/domain/entities/budget.dart';
import 'package:naik_level/domain/entities/money_category.dart';
import 'package:naik_level/domain/entities/money_transaction.dart';
import 'package:naik_level/domain/entities/monthly_spending.dart';
import 'package:naik_level/domain/entities/stat_key.dart';
import 'package:naik_level/domain/entities/wallet.dart';
import 'package:naik_level/domain/entities/xp_source_type.dart';
import 'package:naik_level/domain/xp_calculator.dart';
import 'package:naik_level/features/achievements/achievement_providers.dart';

class MoneyScreen extends ConsumerWidget {
  const MoneyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(moneyRepositoryProvider);
    final now = DateTime.now();
    final currentMonth = '${now.year}-${now.month.toString().padLeft(2, '0')}';

    return Scaffold(
      backgroundColor: PixelColors.background,
      appBar: AppBar(
        title: const Text(
          'MONEY',
          style: TextStyle(fontFamily: 'PressStart2P', fontSize: 14),
        ),
        backgroundColor: PixelColors.surface,
      ),
      body: FutureBuilder<List<Wallet>>(
        future: repo.getAllWallets(),
        builder: (context, walletSnapshot) {
          if (!walletSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final wallets = walletSnapshot.data!;
          final totalBalance = wallets.fold<int>(
            0,
            (sum, w) => sum + w.currentBalance,
          );

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- Saldo Total ---
                PixelPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'SALDO TOTAL',
                        style: TextStyle(
                          fontFamily: 'PressStart2P',
                          fontSize: 10,
                          color: PixelColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        CurrencyFormatter.format(totalBalance),
                        style: const TextStyle(
                          fontFamily: 'PressStart2P',
                          fontSize: 16,
                          color: PixelColors.gold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // --- Daftar Dompet ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'DOMPET',
                      style: TextStyle(
                        fontFamily: 'PressStart2P',
                        fontSize: 10,
                        color: PixelColors.textPrimary,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.settings, color: PixelColors.gold, size: 16),
                      onPressed: () => _showWalletManagement(context, ref),
                      tooltip: 'Kelola Dompet',
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                for (final wallet in wallets)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: PixelPanel(
                      child: Row(
                        children: [
                          Icon(
                            iconForWallet(wallet.icon),
                            color: PixelColors.gold,
                            size: 32,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  wallet.name,
                                  style: const TextStyle(
                                    fontFamily: 'PressStart2P',
                                    fontSize: 10,
                                    color: PixelColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  CurrencyFormatter.format(wallet.currentBalance),
                                  style: const TextStyle(
                                    fontFamily: 'PixelifySans',
                                    fontSize: 12,
                                    color: PixelColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 24),

                // --- Budget Bulanan ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'BUDGET BULANAN',
                      style: TextStyle(
                        fontFamily: 'PressStart2P',
                        fontSize: 10,
                        color: PixelColors.textPrimary,
                      ),
                    ),
                    Row(
                      children: [
                        FutureBuilder<bool>(
                          future: repo.isMonthClosed(currentMonth),
                          builder: (context, snapshot) {
                            if (snapshot.data == true) {
                              return const Icon(Icons.check_circle, color: PixelColors.green, size: 16);
                            }
                            return TextButton(
                              onPressed: () => _showCloseMonthDialog(context, ref, currentMonth),
                              child: const Text(
                                'TUTUP BULAN',
                                style: TextStyle(fontFamily: 'PressStart2P', fontSize: 8, color: PixelColors.gold),
                              ),
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.add, color: PixelColors.gold, size: 16),
                          onPressed: () => _showBudgetDialog(context, ref, currentMonth),
                          tooltip: 'Atur Budget',
                        ),
                      ],
                    ),
                  ],
                ),
                FutureBuilder<List<BudgetStatus>>(
                  future: repo.getBudgetStatusForMonth(currentMonth),
                  builder: (context, budgetSnapshot) {
                    if (!budgetSnapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final budgets = budgetSnapshot.data!;
                    if (budgets.isEmpty) {
                      return const Text(
                        'Belum ada budget untuk bulan ini',
                        style: TextStyle(color: PixelColors.textMuted),
                      );
                    }
                    return Column(
                      children: budgets.map((bs) => _BudgetProgress(budget: bs)).toList(),
                    );
                  },
                ),
                const SizedBox(height: 24),

                // --- Grafik Pengeluaran ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'GRAFIK PENGELUARAN',
                      style: TextStyle(
                        fontFamily: 'PressStart2P',
                        fontSize: 10,
                        color: PixelColors.textPrimary,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.category, color: PixelColors.gold, size: 16),
                      onPressed: () => _showCategoryManagement(context, ref),
                      tooltip: 'Kelola Kategori',
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 200,
                  child: DonutSpendingChart(month: currentMonth),
                ),
                const SizedBox(height: 16),
                const Text(
                  'TREN BULANAN (Pengeluaran)',
                  style: TextStyle(
                    fontFamily: 'PressStart2P',
                    fontSize: 10,
                    color: PixelColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 120,
                  child: MonthlyTrendChart(month: currentMonth),
                ),
                const SizedBox(height: 24),

                // --- Riwayat Transaksi ---
                const Text(
                  'RIWAYAT TRANSAKSI',
                  style: TextStyle(
                    fontFamily: 'PressStart2P',
                    fontSize: 10,
                    color: PixelColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                StreamBuilder<List<MoneyTransaction>>(
                  stream: repo.watchTransactionsByMonth(currentMonth),
                  builder: (context, txSnapshot) {
                    if (!txSnapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final transactions = txSnapshot.data!;
                    if (transactions.isEmpty) {
                      return const Text(
                        'Belum ada transaksi bulan ini',
                        style: TextStyle(color: PixelColors.textMuted),
                      );
                    }
                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: transactions.length,
                      itemBuilder: (context, index) {
                        final tx = transactions[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Dismissible(
                            key: Key('tx_${tx.id}'),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              color: PixelColors.red,
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 16),
                              child: const Icon(Icons.delete, color: Colors.white),
                            ),
                            confirmDismiss: (direction) async {
                              return await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('Hapus Transaksi?'),
                                  content: const Text('XP Wealth akan dikurangi.'),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx, false),
                                      child: const Text('BATAL'),
                                    ),
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx, true),
                                      child: const Text('HAPUS', style: TextStyle(color: PixelColors.red)),
                                    ),
                                  ],
                                ),
                              );
                            },
                            onDismissed: (direction) async {
                              await repo.deleteTransaction(tx.id);
                              await ref.read(xpRepositoryProvider).removeBySource(XpSourceType.finance, tx.id);
                              await ref.read(xpRepositoryProvider).removeBySource(XpSourceType.financeSavings, tx.id);
                            },
                            child: GestureDetector(
                              onTap: () => _showTransactionSheet(context, ref, editTransaction: tx),
                              child: PixelPanel(
                                child: Row(
                                  children: [
                                    _TransactionKindIcon(tx.kind),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${CurrencyFormatter.format(tx.amount)} ${tx.note != null ? "- ${tx.note}" : ""}',
                                            style: const TextStyle(
                                              fontFamily: 'PixelifySans',
                                              fontSize: 12,
                                              color: PixelColors.textPrimary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showTransactionSheet(context, ref),
        backgroundColor: PixelColors.gold,
        child: const Icon(Icons.add, color: PixelColors.background),
      ),
    );
  }

  void _showCloseMonthDialog(BuildContext context, WidgetRef ref, String currentMonth) async {
    final repo = ref.read(moneyRepositoryProvider);
    final xpRepo = ref.read(xpRepositoryProvider);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tutup Bulan?'),
        content: const Text('Bonus +100 XP akan diberikan jika total pengeluaran di bawah budget.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('BATAL')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('YA')),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await repo.closeMonth(currentMonth, xpRepo: xpRepo);
      // Rebuild to update button
      ref.invalidate(moneyRepositoryProvider); // Force refresh
    }
  }

  void _showBudgetDialog(BuildContext context, WidgetRef ref, String currentMonth) async {
    final repo = ref.read(moneyRepositoryProvider);
    final categories = await repo.getAllCategories();
    final expenseCategories = categories.where((c) => c.kind == TransactionKind.expense).toList();

    if (!context.mounted) return;

    final selectedCategory = ValueNotifier<int?>(expenseCategories.isNotEmpty ? expenseCategories.first.id : null);
    final limitCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: PixelColors.surface,
          shape: const RoundedRectangleBorder(),
          title: const Text(
            'ATUR BUDGET',
            style: TextStyle(
              fontFamily: 'PressStart2P',
              fontSize: 12,
              color: PixelColors.textPrimary,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ValueListenableBuilder<int?>(
                valueListenable: selectedCategory,
                builder: (context, val, _) {
                  return DropdownButtonFormField<int>(
                    decoration: const InputDecoration(
                      labelText: 'Kategori',
                      filled: true,
                      fillColor: PixelColors.background,
                    ),
                    initialValue: val,
                    items: expenseCategories.map((c) {
                      return DropdownMenuItem<int>(
                        value: c.id,
                        child: Text(c.name),
                      );
                    }).toList(),
                    onChanged: (v) => selectedCategory.value = v,
                  );
                },
              ),
              const SizedBox(height: 16),
              PixelTextField(
                controller: limitCtrl,
                label: 'Batas Nominal (Rp)',
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('BATAL', style: TextStyle(color: PixelColors.textMuted)),
            ),
            PixelButton(
              label: 'SIMPAN',
              onPressed: () async {
                final limit = int.tryParse(limitCtrl.text) ?? 0;
                if (selectedCategory.value != null && limit > 0) {
                  await repo.upsertBudget(
                    categoryId: selectedCategory.value!,
                    month: currentMonth,
                    limitAmount: limit,
                  );
                }
                if (dialogCtx.mounted) {
                  Navigator.of(dialogCtx).pop();
                }
              },
            ),
          ],
        );
      },
    );
  }

  void _showTransactionSheet(BuildContext context, WidgetRef ref, {MoneyTransaction? editTransaction}) async {
    final repo = ref.read(moneyRepositoryProvider);
    final xpRepo = ref.read(xpRepositoryProvider);
    final clock = ref.read(clockProvider);

    final isEditing = editTransaction != null;

    final kindCtrl = ValueNotifier<TransactionKind>(editTransaction?.kind ?? TransactionKind.expense);
    final amountCtrl = TextEditingController(text: isEditing ? editTransaction.amount.toString() : '');
    final noteCtrl = TextEditingController(text: isEditing ? (editTransaction.note ?? '') : '');
    final categoryId = ValueNotifier<int?>(editTransaction?.categoryId);
    final walletId = ValueNotifier<int?>(editTransaction?.walletId);
    final toWalletId = ValueNotifier<int?>(editTransaction?.toWalletId);
    final date = ValueNotifier<DateTime>(editTransaction?.occurredAt ?? clock.now());

    final categories = await repo.getAllCategories();
    final wallets = await repo.getAllWallets();

    if (!context.mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setState) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Container(
              color: PixelColors.surface,
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'CATAT TRANSAKSI',
                      style: TextStyle(
                        fontFamily: 'PressStart2P',
                        fontSize: 12,
                        color: PixelColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Choice Kind
                    ValueListenableBuilder<TransactionKind>(
                      valueListenable: kindCtrl,
                      builder: (context, currentKind, _) {
                        return Row(
                          children: [
                            _KindChip(TransactionKind.expense, 'Pengeluaran', currentKind, (k) => kindCtrl.value = k),
                            const SizedBox(width: 8),
                            _KindChip(TransactionKind.income, 'Pemasukan', currentKind, (k) => kindCtrl.value = k),
                            const SizedBox(width: 8),
                            _KindChip(TransactionKind.transfer, 'Transfer', currentKind, (k) => kindCtrl.value = k),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 16),

                    // Amount
                    PixelTextField(
                      controller: amountCtrl,
                      label: 'Nominal (Rp)',
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                    const SizedBox(height: 16),

                    // Category Dropdown
                    ValueListenableBuilder<TransactionKind>(
                      valueListenable: kindCtrl,
                      builder: (context, currentKind, _) {
                        final filteredCategories = categories.where((c) => c.kind == currentKind).toList();
                        return DropdownButtonFormField<int>(
                          decoration: const InputDecoration(
                            labelText: 'Kategori',
                            filled: true,
                            fillColor: PixelColors.background,
                          ),
                          initialValue: categoryId.value,
                          items: filteredCategories.map((c) {
                            return DropdownMenuItem<int>(
                              value: c.id,
                              child: Text(c.name),
                            );
                          }).toList(),
                          onChanged: (v) => categoryId.value = v,
                        );
                      },
                    ),
                    const SizedBox(height: 16),

                    // Wallet Dropdown
                    DropdownButtonFormField<int>(
                      decoration: const InputDecoration(
                        labelText: 'Dompet Asal',
                        filled: true,
                        fillColor: PixelColors.background,
                      ),
                      initialValue: walletId.value,
                      items: wallets.map((w) {
                        return DropdownMenuItem<int>(
                          value: w.id,
                          child: Text(w.name),
                        );
                      }).toList(),
                      onChanged: (v) => walletId.value = v,
                    ),
                    const SizedBox(height: 16),

                    // To Wallet Dropdown (only for transfer)
                    ValueListenableBuilder<TransactionKind>(
                      valueListenable: kindCtrl,
                      builder: (context, currentKind, _) {
                        if (currentKind != TransactionKind.transfer) return const SizedBox.shrink();
                        return Column(
                          children: [
                            DropdownButtonFormField<int>(
                              decoration: const InputDecoration(
                                labelText: 'Dompet Tujuan',
                                filled: true,
                                fillColor: PixelColors.background,
                              ),
                              initialValue: toWalletId.value,
                              items: wallets.map((w) {
                                return DropdownMenuItem<int>(
                                  value: w.id,
                                  child: Text(w.name),
                                );
                              }).toList(),
                              onChanged: (v) => toWalletId.value = v,
                            ),
                            const SizedBox(height: 16),
                          ],
                        );
                      },
                    ),

                    // Note
                    PixelTextField(
                      controller: noteCtrl,
                      label: 'Catatan (Opsional)',
                    ),
                    const SizedBox(height: 24),

                    // Save Button
                    PixelButton(
                      label: isEditing ? 'UBAH' : 'SIMPAN',
                      icon: Icons.save,
                      onPressed: () async {
                        final amount = int.tryParse(amountCtrl.text) ?? 0;
                        if (amount <= 0 || walletId.value == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Lengkapi data transaksi')),
                          );
                          return;
                        }

                        if (isEditing) {
                          // Update transaksi dan sesuaikan XP
                          await repo.updateTransaction(
                            id: editTransaction.id,
                            kind: kindCtrl.value.name,
                            amount: amount,
                            categoryId: categoryId.value ?? categories.first.id,
                            walletId: walletId.value!,
                            toWalletId: kindCtrl.value == TransactionKind.transfer ? toWalletId.value : null,
                            note: noteCtrl.text.isNotEmpty ? noteCtrl.text : null,
                            occurredAt: date.value,
                          );

                          // Hapus XP lama, hitung ulang
                          await xpRepo.removeBySource(XpSourceType.finance, editTransaction.id);
                          await xpRepo.removeBySource(XpSourceType.financeSavings, editTransaction.id);

                          final txId = editTransaction.id;

                          // --- Wealth XP (PRD F8-AC8 & 7.6) ---
                          final financeXpToday = await xpRepo.financeXpEarnedOn(date.value);
                          if (financeXpToday == 0) {
                            final earnedToday = await xpRepo.capRelevantXpEarnedOn(StatKey.wlt, date.value);
                            const rawXp = GameConfig.wealthXpPerTransaction;
                            final cappedXp = const XpCalculator().applyDailyCap(rawXp: rawXp, earnedToday: earnedToday);

                            if (cappedXp > 0) {
                              await xpRepo.award(
                                stat: StatKey.wlt,
                                amount: cappedXp,
                                sourceType: XpSourceType.finance,
                                sourceId: txId,
                                occurredAt: date.value,
                              );
                            }
                          }

                          final cat = categories.firstWhere((c) => c.id == (categoryId.value ?? categories.first.id));
                          if (cat.name == 'Tabungan / Investasi' && kindCtrl.value == TransactionKind.expense) {
                            final savingsXpToday = await xpRepo.financeSavingsXpEarnedOn(date.value);
                            if (savingsXpToday == 0) {
                              final earnedToday = await xpRepo.capRelevantXpEarnedOn(StatKey.wlt, date.value);
                              final rawXp = (amount / GameConfig.wealthXpSavingsDivisor).floor().clamp(0, GameConfig.wealthXpSavingsMax);
                              
                              if (rawXp > 0) {
                                final cappedXp = const XpCalculator().applyDailyCap(rawXp: rawXp, earnedToday: earnedToday);
                                if (cappedXp > 0) {
                                  await xpRepo.award(
                                    stat: StatKey.wlt,
                                    amount: cappedXp,
                                    sourceType: XpSourceType.financeSavings,
                                    sourceId: txId,
                                    occurredAt: date.value,
                                  );
                                }
                              }
                            }
                          }
                        } else {
                          final txId = await repo.createTransaction(
                            kind: kindCtrl.value.name,
                            amount: amount,
                            categoryId: categoryId.value ?? categories.first.id,
                            walletId: walletId.value!,
                            toWalletId: kindCtrl.value == TransactionKind.transfer ? toWalletId.value : null,
                            note: noteCtrl.text.isNotEmpty ? noteCtrl.text : null,
                            occurredAt: date.value,
                          );

                          // --- Wealth XP (PRD F8-AC8 & 7.6) ---
                          // 1. Catat transaksi: +5 XP (1x/hari)
                          final financeXpToday = await xpRepo.financeXpEarnedOn(date.value);
                          if (financeXpToday == 0) {
                            final earnedToday = await xpRepo.capRelevantXpEarnedOn(StatKey.wlt, date.value);
                            const rawXp = GameConfig.wealthXpPerTransaction;
                            final cappedXp = const XpCalculator().applyDailyCap(rawXp: rawXp, earnedToday: earnedToday);

                            if (cappedXp > 0) {
                              await xpRepo.award(
                                stat: StatKey.wlt,
                                amount: cappedXp,
                                sourceType: XpSourceType.finance,
                                sourceId: txId,
                                occurredAt: date.value,
                              );
                            }
                          }

                          // 2. Menabung: +XP proporsional (1x/hari)
                          // Cek jika kategori adalah 'Tabungan / Investasi'
                          final cat = categories.firstWhere((c) => c.id == (categoryId.value ?? categories.first.id));
                          if (cat.name == 'Tabungan / Investasi' && kindCtrl.value == TransactionKind.expense) {
                            final savingsXpToday = await xpRepo.financeSavingsXpEarnedOn(date.value);
                            if (savingsXpToday == 0) {
                              final earnedToday = await xpRepo.capRelevantXpEarnedOn(StatKey.wlt, date.value);
                              final rawXp = (amount / GameConfig.wealthXpSavingsDivisor).floor().clamp(0, GameConfig.wealthXpSavingsMax);
                              
                              if (rawXp > 0) {
                                final cappedXp = const XpCalculator().applyDailyCap(rawXp: rawXp, earnedToday: earnedToday);
                                if (cappedXp > 0) {
                                  await xpRepo.award(
                                    stat: StatKey.wlt,
                                    amount: cappedXp,
                                    sourceType: XpSourceType.financeSavings,
                                    sourceId: txId,
                                    occurredAt: date.value,
                                  );
                                }
                              }
                            }
                          }
                        }

                        if (sheetContext.mounted) {
                          await ref.read(achievementNotifierProvider.notifier).evaluateAndUnlock(context: sheetContext);
                          if (sheetContext.mounted) {
                            Navigator.of(sheetContext).pop();
                          }
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showWalletManagement(BuildContext context, WidgetRef ref) async {
    final repo = ref.read(moneyRepositoryProvider);
    if (!context.mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.8,
            ),
            decoration: const BoxDecoration(
              color: PixelColors.surface,
              border: Border(top: BorderSide(color: PixelColors.border, width: 2)),
            ),
            padding: const EdgeInsets.all(16),
            child: FutureBuilder<List<Wallet>>(
              future: repo.getAllWallets(),
              builder: (ctx, snapshot) {
                final wallets = snapshot.data ?? [];
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'KELOLA DOMPET',
                          style: TextStyle(
                            fontFamily: 'PressStart2P',
                            fontSize: 12,
                            color: PixelColors.textPrimary,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add_circle, color: PixelColors.gold),
                          onPressed: () async {
                            await _showWalletFormDialog(ctx, repo);
                            setSheetState(() {});
                            ref.invalidate(moneyRepositoryProvider);
                          },
                          tooltip: 'Tambah Dompet',
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ListView.builder(
                        itemCount: wallets.length,
                        itemBuilder: (ctx, index) {
                          final wallet = wallets[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: PixelPanel(
                              child: Row(
                                children: [
                                  Icon(
                                    iconForWallet(wallet.icon),
                                    color: PixelColors.gold,
                                    size: 24,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          wallet.name,
                                          style: const TextStyle(
                                            fontFamily: 'PressStart2P',
                                            fontSize: 9,
                                            color: PixelColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${wallet.typeName} • ${CurrencyFormatter.format(wallet.currentBalance)}',
                                          style: const TextStyle(
                                            fontFamily: 'PixelifySans',
                                            fontSize: 11,
                                            color: PixelColors.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.edit, color: PixelColors.textMuted, size: 18),
                                    onPressed: () async {
                                      await _showWalletFormDialog(ctx, repo, editWallet: wallet);
                                      setSheetState(() {});
                                      ref.invalidate(moneyRepositoryProvider);
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: PixelColors.red, size: 18),
                                    onPressed: () async {
                                      final hasTx = await repo.hasTransactionsForWallet(wallet.id);
                                      if (hasTx) {
                                        if (ctx.mounted) {
                                          ScaffoldMessenger.of(ctx).showSnackBar(
                                            const SnackBar(content: Text('Dompet masih memiliki transaksi terkait')),
                                          );
                                        }
                                        return;
                                      }
                                      if (wallets.length <= 1) {
                                        if (ctx.mounted) {
                                          ScaffoldMessenger.of(ctx).showSnackBar(
                                            const SnackBar(content: Text('Minimal harus ada 1 dompet')),
                                          );
                                        }
                                        return;
                                      }
                                      if (!ctx.mounted) return;
                                      final confirm = await showDialog<bool>(
                                        context: ctx,
                                        builder: (c) => AlertDialog(
                                          backgroundColor: PixelColors.surface,
                                          title: const Text('Hapus Dompet?'),
                                          content: Text('Dompet "${wallet.name}" akan dihapus permanen.'),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.pop(c, false),
                                              child: const Text('BATAL'),
                                            ),
                                            TextButton(
                                              onPressed: () => Navigator.pop(c, true),
                                              child: const Text('HAPUS', style: TextStyle(color: PixelColors.red)),
                                            ),
                                          ],
                                        ),
                                      );
                                      if (confirm == true) {
                                        await repo.deleteWallet(wallet.id);
                                        setSheetState(() {});
                                        ref.invalidate(moneyRepositoryProvider);
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _showWalletFormDialog(
    BuildContext context,
    MoneyRepository repo, {
    Wallet? editWallet,
  }) async {
    final isEditing = editWallet != null;
    final nameCtrl = TextEditingController(text: editWallet?.name ?? '');
    final balanceCtrl = TextEditingController(text: editWallet?.initialBalance.toString() ?? '0');
    final selectedType = ValueNotifier<WalletType>(editWallet?.type ?? WalletType.cash);
    final selectedIcon = ValueNotifier<String>(editWallet?.icon ?? 'account_balance_wallet');

    final availableIcons = [
      'account_balance_wallet',
      'account_balance',
      'credit_card',
      'payments',
      'savings',
    ];

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: PixelColors.surface,
          shape: const RoundedRectangleBorder(),
          title: Text(
            isEditing ? 'UBAH DOMPET' : 'TAMBAH DOMPET',
            style: const TextStyle(
              fontFamily: 'PressStart2P',
              fontSize: 12,
              color: PixelColors.textPrimary,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PixelTextField(
                  controller: nameCtrl,
                  label: 'Nama Dompet',
                ),
                const SizedBox(height: 12),
                ValueListenableBuilder<WalletType>(
                  valueListenable: selectedType,
                  builder: (context, val, _) {
                    return DropdownButtonFormField<WalletType>(
                      decoration: const InputDecoration(
                        labelText: 'Jenis Akun',
                        filled: true,
                        fillColor: PixelColors.background,
                      ),
                      initialValue: val,
                      items: WalletType.values.map((t) {
                        return DropdownMenuItem(value: t, child: Text(t.typeName));
                      }).toList(),
                      onChanged: (v) {
                        if (v != null) selectedType.value = v;
                      },
                    );
                  },
                ),
                const SizedBox(height: 12),
                PixelTextField(
                  controller: balanceCtrl,
                  label: 'Saldo Awal (Rp)',
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Ikon:',
                  style: TextStyle(fontFamily: 'PixelifySans', color: PixelColors.textMuted),
                ),
                const SizedBox(height: 8),
                ValueListenableBuilder<String>(
                  valueListenable: selectedIcon,
                  builder: (context, val, _) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: availableIcons.map((ic) {
                        final isSel = ic == val;
                        return GestureDetector(
                          onTap: () => selectedIcon.value = ic,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isSel ? PixelColors.gold : PixelColors.background,
                              border: Border.all(color: PixelColors.border, width: 2),
                            ),
                            child: Icon(
                              iconForWallet(ic),
                              color: isSel ? PixelColors.background : PixelColors.textPrimary,
                              size: 20,
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('BATAL', style: TextStyle(color: PixelColors.textMuted)),
            ),
            PixelButton(
              label: 'SIMPAN',
              onPressed: () async {
                final name = nameCtrl.text.trim();
                final balance = int.tryParse(balanceCtrl.text) ?? 0;
                if (name.isEmpty) return;

                if (isEditing) {
                  await repo.updateWallet(
                    id: editWallet.id,
                    name: name,
                    type: selectedType.value,
                    icon: selectedIcon.value,
                    initialBalance: balance,
                  );
                } else {
                  await repo.createWallet(
                    name: name,
                    type: selectedType.value,
                    icon: selectedIcon.value,
                    initialBalance: balance,
                  );
                }
                if (dialogCtx.mounted) {
                  Navigator.of(dialogCtx).pop();
                }
              },
            ),
          ],
        );
      },
    );
  }

  void _showCategoryManagement(BuildContext context, WidgetRef ref) async {
    final repo = ref.read(moneyRepositoryProvider);
    if (!context.mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.8,
            ),
            decoration: const BoxDecoration(
              color: PixelColors.surface,
              border: Border(top: BorderSide(color: PixelColors.border, width: 2)),
            ),
            padding: const EdgeInsets.all(16),
            child: FutureBuilder<List<MoneyCategory>>(
              future: repo.getAllCategories(),
              builder: (ctx, snapshot) {
                final categories = snapshot.data ?? [];
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'KELOLA KATEGORI',
                          style: TextStyle(
                            fontFamily: 'PressStart2P',
                            fontSize: 12,
                            color: PixelColors.textPrimary,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add_circle, color: PixelColors.gold),
                          onPressed: () async {
                            await _showCategoryFormDialog(ctx, repo);
                            setSheetState(() {});
                            ref.invalidate(moneyRepositoryProvider);
                          },
                          tooltip: 'Tambah Kategori',
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ListView.builder(
                        itemCount: categories.length,
                        itemBuilder: (ctx, index) {
                          final category = categories[index];
                          final isExpense = category.kind == TransactionKind.expense;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: PixelPanel(
                              child: Row(
                                children: [
                                  Icon(
                                    iconForMoneyCategory(category.icon),
                                    color: isExpense ? PixelColors.red : PixelColors.green,
                                    size: 24,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          category.name,
                                          style: const TextStyle(
                                            fontFamily: 'PressStart2P',
                                            fontSize: 9,
                                            color: PixelColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${isExpense ? "Pengeluaran" : "Pemasukan"} • ${category.isCustom ? "Kustom" : "Bawaan"}',
                                          style: TextStyle(
                                            fontFamily: 'PixelifySans',
                                            fontSize: 11,
                                            color: category.isCustom ? PixelColors.gold : PixelColors.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (category.isCustom) ...[
                                    IconButton(
                                      icon: const Icon(Icons.edit, color: PixelColors.textMuted, size: 18),
                                      onPressed: () async {
                                        await _showCategoryFormDialog(ctx, repo, editCategory: category);
                                        setSheetState(() {});
                                        ref.invalidate(moneyRepositoryProvider);
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: PixelColors.red, size: 18),
                                      onPressed: () async {
                                        final hasTx = await repo.hasTransactionsForCategory(category.id);
                                        if (hasTx) {
                                          if (ctx.mounted) {
                                            ScaffoldMessenger.of(ctx).showSnackBar(
                                              const SnackBar(content: Text('Kategori masih memiliki transaksi terkait')),
                                            );
                                          }
                                          return;
                                        }
                                        if (!ctx.mounted) return;
                                        final confirm = await showDialog<bool>(
                                          context: ctx,
                                          builder: (c) => AlertDialog(
                                            backgroundColor: PixelColors.surface,
                                            title: const Text('Hapus Kategori?'),
                                            content: Text('Kategori "${category.name}" akan dihapus permanen.'),
                                            actions: [
                                              TextButton(
                                                onPressed: () => Navigator.pop(c, false),
                                                child: const Text('BATAL'),
                                              ),
                                              TextButton(
                                                onPressed: () => Navigator.pop(c, true),
                                                child: const Text('HAPUS', style: TextStyle(color: PixelColors.red)),
                                              ),
                                            ],
                                          ),
                                        );
                                        if (confirm == true) {
                                          await repo.deleteCategory(category.id);
                                          setSheetState(() {});
                                          ref.invalidate(moneyRepositoryProvider);
                                        }
                                      },
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _showCategoryFormDialog(
    BuildContext context,
    MoneyRepository repo, {
    MoneyCategory? editCategory,
  }) async {
    final isEditing = editCategory != null;
    final nameCtrl = TextEditingController(text: editCategory?.name ?? '');
    final selectedKind = ValueNotifier<TransactionKind>(editCategory?.kind ?? TransactionKind.expense);
    final selectedIcon = ValueNotifier<String>(editCategory?.icon ?? 'shopping_bag');

    final availableIcons = [
      'shopping_bag',
      'restaurant',
      'directions_bus',
      'receipt_long',
      'sports_esports',
      'medical_services',
      'school',
      'savings',
      'payments',
      'card_giftcard',
      'laptop_mac',
      'trending_up',
      'redeem',
      'attach_money',
      'flight',
      'pets',
      'local_cafe',
      'fitness_center',
      'more_horiz',
    ];

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: PixelColors.surface,
          shape: const RoundedRectangleBorder(),
          title: Text(
            isEditing ? 'UBAH KATEGORI' : 'TAMBAH KATEGORI',
            style: const TextStyle(
              fontFamily: 'PressStart2P',
              fontSize: 12,
              color: PixelColors.textPrimary,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PixelTextField(
                  controller: nameCtrl,
                  label: 'Nama Kategori',
                ),
                const SizedBox(height: 12),
                ValueListenableBuilder<TransactionKind>(
                  valueListenable: selectedKind,
                  builder: (context, val, _) {
                    return Row(
                      children: [
                        _KindChip(TransactionKind.expense, 'Pengeluaran', val, (k) => selectedKind.value = k),
                        const SizedBox(width: 8),
                        _KindChip(TransactionKind.income, 'Pemasukan', val, (k) => selectedKind.value = k),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 12),
                const Text(
                  'Ikon:',
                  style: TextStyle(fontFamily: 'PixelifySans', color: PixelColors.textMuted),
                ),
                const SizedBox(height: 8),
                ValueListenableBuilder<String>(
                  valueListenable: selectedIcon,
                  builder: (context, val, _) {
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: availableIcons.map((ic) {
                        final isSel = ic == val;
                        return GestureDetector(
                          onTap: () => selectedIcon.value = ic,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: isSel ? PixelColors.gold : PixelColors.background,
                              border: Border.all(color: PixelColors.border, width: 2),
                            ),
                            child: Icon(
                              iconForMoneyCategory(ic),
                              color: isSel ? PixelColors.background : PixelColors.textPrimary,
                              size: 20,
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('BATAL', style: TextStyle(color: PixelColors.textMuted)),
            ),
            PixelButton(
              label: 'SIMPAN',
              onPressed: () async {
                final name = nameCtrl.text.trim();
                if (name.isEmpty) return;

                if (isEditing) {
                  await repo.updateCategory(
                    id: editCategory.id,
                    name: name,
                    kind: selectedKind.value,
                    icon: selectedIcon.value,
                  );
                } else {
                  await repo.createCategory(
                    name: name,
                    kind: selectedKind.value,
                    icon: selectedIcon.value,
                  );
                }
                if (dialogCtx.mounted) {
                  Navigator.of(dialogCtx).pop();
                }
              },
            ),
          ],
        );
      },
    );
  }
}

class MonthlyTrendChart extends ConsumerWidget {
  const MonthlyTrendChart({required this.month, super.key});
  final String month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(moneyRepositoryProvider);
    return FutureBuilder<List<MonthlySpending>>(
      future: repo.getMonthlySpendingTrend(months: 6),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Text(
              'Belum ada data tren',
              style: TextStyle(color: PixelColors.textMuted),
            ),
          );
        }
        final data = snapshot.data!;
        final maxVal = data.fold<int>(0, (max, m) => m.totalExpense > max ? m.totalExpense : max);

        final spots = [
          for (var i = 0; i < data.length; i++)
            FlSpot(i.toDouble(), data[i].totalExpense.toDouble()),
        ];

        return LineChart(
          LineChartData(
            backgroundColor: PixelColors.background,
            titlesData: FlTitlesData(
              leftTitles: const AxisTitles(axisNameWidget: null),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    final idx = value.toInt();
                    if (idx < 0 || idx >= data.length) return const SizedBox.shrink();
                    final month = data[idx].month;
                    final parts = month.split('-');
                    return Text(
                      parts[1],
                      style: const TextStyle(
                        fontFamily: 'PixelifySans',
                        fontSize: 9,
                        color: PixelColors.textMuted,
                      ),
                    );
                  },
                  interval: 1,
                ),
              ),
            ),
            minX: 0,
            maxX: data.length > 1 ? data.length - 1.0 : 1.0,
            minY: 0,
            maxY: maxVal == 0 ? 1000000 : maxVal * 1.1,
            lineBarsData: [
              LineChartBarData(
                isStrokeCapRound: true,
                spots: spots,
                color: PixelColors.gold,
                dotData: const FlDotData(show: true),
                barWidth: 2,
              ),
            ],
            gridData: const FlGridData(show: false),
          ),
        );
      },
    );
  }
}

class _KindChip extends StatelessWidget {
  const _KindChip(this.kind, this.label, this.selectedKind, this.onSelect);

  final TransactionKind kind;
  final String label;
  final TransactionKind selectedKind;
  final ValueChanged<TransactionKind> onSelect;

  @override
  Widget build(BuildContext context) {
    final selected = kind == selectedKind;
    return GestureDetector(
      onTap: () => onSelect(kind),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? PixelColors.gold : PixelColors.surface,
          border: Border.all(color: PixelColors.border, width: 2),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'PixelifySans',
            fontSize: 12,
            color: selected ? PixelColors.background : PixelColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _TransactionKindIcon extends StatelessWidget {
  const _TransactionKindIcon(this.kind);
  final TransactionKind kind;

  @override
  Widget build(BuildContext context) {
    final iconData = switch (kind) {
      TransactionKind.income => Icons.trending_up,
      TransactionKind.expense => Icons.remove,
      TransactionKind.transfer => Icons.swap_horiz,
    };
    final color = switch (kind) {
      TransactionKind.income => PixelColors.green,
      TransactionKind.expense => PixelColors.red,
      TransactionKind.transfer => PixelColors.gold,
    };
    return Icon(iconData, size: 20, color: color);
  }
}

class DonutSpendingChart extends ConsumerWidget {
  const DonutSpendingChart({required this.month, super.key});
  final String month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(moneyRepositoryProvider);
    return FutureBuilder<List<BudgetStatus>>(
      future: repo.getBudgetStatusForMonth(month),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Text(
              'Belum ada data pengeluaran',
              style: TextStyle(color: PixelColors.textMuted),
            ),
          );
        }
        final budgets = snapshot.data!;
        final totalSpent = budgets.fold<int>(0, (sum, b) => sum + b.spent);
        if (totalSpent == 0) {
          return const Center(
            child: Text(
              'Belum ada pengeluaran',
              style: TextStyle(color: PixelColors.textMuted),
            ),
          );
        }

        final sections = budgets.where((b) => b.spent > 0).map((b) {
          final color = switch (b.level) {
            BudgetLevel.safe => PixelColors.green,
            BudgetLevel.warning => PixelColors.statDis,
            BudgetLevel.over => PixelColors.red,
          };
          return PieChartSectionData(
            value: b.spent.toDouble(),
            color: color,
            title: '${((b.spent / totalSpent) * 100).toStringAsFixed(0)}%',
            radius: 40,
            titleStyle: const TextStyle(
              fontSize: 10,
              fontFamily: 'PressStart2P',
              color: PixelColors.background,
            ),
          );
        }).toList();

        return PieChart(
          PieChartData(
            sections: sections,
            centerSpaceRadius: 30,
            sectionsSpace: 2,
          ),
        );
      },
    );
  }
}

class _BudgetProgress extends StatelessWidget {
  const _BudgetProgress({required this.budget});
  final BudgetStatus budget;

  @override
  Widget build(BuildContext context) {
    final color = switch (budget.level) {
      BudgetLevel.safe => PixelColors.green,
      BudgetLevel.warning => PixelColors.statDis,
      BudgetLevel.over => PixelColors.red,
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: PixelPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  budget.categoryName,
                  style: const TextStyle(
                    fontFamily: 'PressStart2P',
                    fontSize: 10,
                    color: PixelColors.textPrimary,
                  ),
                ),
                Text(
                  '${CurrencyFormatter.format(budget.spent)} / ${CurrencyFormatter.format(budget.budget.limitAmount)}',
                  style: const TextStyle(
                    fontFamily: 'PixelifySans',
                    fontSize: 12,
                    color: PixelColors.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: budget.ratio.clamp(0.0, 1.0),
              color: color,
              backgroundColor: PixelColors.background,
              minHeight: 8,
            ),
          ],
        ),
      ),
    );
  }
}