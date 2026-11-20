import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:naik_level/data/db/tables.dart';
import 'package:naik_level/domain/default_activity_categories.dart';
import 'package:naik_level/domain/default_money_categories.dart';
import 'package:naik_level/domain/entities/stat_key.dart';
import 'package:naik_level/domain/quests/quest_templates.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    PlayerCharacters,
    Stats,
    XpEvents,
    ActivityCategories,
    ActivityLogs,
    Settings,
    StreakState,
    Quests,
    QuestSteps,
    AchievementUnlocks,
    Wallets,
    MoneyCategories,
    Transactions,
    Budgets,
    InsightsShown,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Untuk test: berikan executor in-memory.
  AppDatabase(super.e);

  /// Database produksi (file SQLite di penyimpanan aplikasi).
  AppDatabase.defaults() : super(driftDatabase(name: 'naik_level'));

  /// Naikkan angka ini setiap skema berubah, lalu tulis migrasinya.
  /// v1: karakter, stats, ledger XP, settings.
  /// v2: kategori & log aktivitas (F4).
  /// v3: streak state (F9).
  /// v4: quests + quest steps (F6).
  /// v5: achievement unlocks (F7).
  /// v6: wallets, money_categories, transactions, budgets (F8).
  /// v7: insights_shown (F12).
  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      // Semua stat mulai Level 1 dengan 0 XP (PRD F1-AC2).
      await batch((b) {
        b.insertAll(stats, [
          for (final stat in StatKey.values)
            StatsCompanion.insert(statKey: stat.code),
        ]);
      });
      await _seedActivityCategories();
      // Streak awal kosong.
      await into(streakState).insert(StreakStateCompanion.insert());
      // Template quest bawaan (PRD F6-AC2).
      await _seedDefaultQuests();
      // Default wallet & money categories
      await _seedDefaultMoneyData();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(activityCategories);
        await m.createTable(activityLogs);
        await _seedActivityCategories();
      }
      if (from < 3) {
        await m.createTable(streakState);
        await into(streakState).insert(StreakStateCompanion.insert());
      }
      if (from < 4) {
        await m.createTable(quests);
        await m.createTable(questSteps);
        await _seedDefaultQuests();
      }
      if (from < 5) {
        await m.createTable(achievementUnlocks);
      }
      if (from < 6) {
        await m.createTable(wallets);
        await m.createTable(moneyCategories);
        await m.createTable(transactions);
        await m.createTable(budgets);
        await _seedDefaultMoneyData();
      }
      if (from < 7) {
        await m.createTable(insightsShown);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> _seedDefaultMoneyData() async {
    final walletCount = await wallets.count().getSingle();
    if (walletCount == 0) {
      // Default wallet: Dompet Utama (Tunai)
      await into(wallets).insert(
        WalletsCompanion.insert(
          name: 'Dompet Utama',
          type: 'cash',
          icon: 'account_balance_wallet',
          initialBalance: const Value(0),
        ),
      );
    }

    final catCount = await moneyCategories.count().getSingle();
    if (catCount == 0) {
      await batch((b) {
        b.insertAll(moneyCategories, [
          for (final c in defaultMoneyCategories)
            MoneyCategoriesCompanion.insert(
              name: c.name,
              kind: c.kind.name,
              icon: c.icon,
            ),
        ]);
      });
    }
  }

  /// Kategori bawaan hanya diisi bila tabel masih kosong, sehingga aman
  /// dipanggil pada database baru maupun hasil migrasi.
  Future<void> _seedActivityCategories() async {
    final existing = await activityCategories.count().getSingle();
    if (existing > 0) {
      return;
    }

    await batch((b) {
      b.insertAll(activityCategories, [
        for (final category in defaultActivityCategories)
          ActivityCategoriesCompanion.insert(
            name: category.name,
            statKey: category.stat.code,
            xpRate: category.xpRate,
            icon: category.icon,
          ),
      ]);
    });
  }

  /// Seeds semua template quest (PRD F6-AC2) — aman dipanggil kapan pun.
  Future<void> _seedDefaultQuests() async {
    final existing = await quests.count().getSingle();
    if (existing > 0) {
      return;
    }

    for (final template in defaultQuestTemplates) {
      final deadline = template.deadlineDaysFromNow == null
          ? null
          : DateTime.now().add(
              Duration(days: template.deadlineDaysFromNow ?? 7),
            );

      final id = await into(quests).insert(
        QuestsCompanion.insert(
          title: template.title,
          questType: template.questType.name,
          statKey: template.stat.code,
          rewardXp: template.rewardXp,
          deadline: Value(deadline),
          templateId: Value(template.id),
        ),
      );

      for (final step in template.steps) {
        await into(questSteps).insert(
          QuestStepsCompanion.insert(
            questId: id,
            stepIndex: step.index,
            title: step.title,
            done: Value(step.done),
          ),
        );
      }
    }
  }
}
