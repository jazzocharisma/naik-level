import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:file_picker/file_picker.dart';
import 'package:naik_level/data/db/app_database.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Repository untuk backup & restore data (PRD F14).
class BackupRepository {
  BackupRepository(this._db);

  final AppDatabase _db;

  static const int currentSchemaVersion = 1;

  /// Ekspor seluruh database ke JSON berversi skema.
  Future<Map<String, dynamic>> exportToJson() async {
    final characters = await _db.select(_db.playerCharacters).get();
    final stats = await _db.select(_db.stats).get();
    final activityCategories = await _db.select(_db.activityCategories).get();
    final activityLogs = await _db.select(_db.activityLogs).get();
    final xpEvents = await _db.select(_db.xpEvents).get();
    final quests = await _db.select(_db.quests).get();
    final questSteps = await _db.select(_db.questSteps).get();
    final achievementUnlocks = await _db.select(_db.achievementUnlocks).get();
    final streakState = await _db.streakState.select().get();
    final wallets = await _db.select(_db.wallets).get();
    final moneyCategories = await _db.select(_db.moneyCategories).get();
    final transactions = await _db.select(_db.transactions).get();
    final budgets = await _db.select(_db.budgets).get();
    final settings = await _db.select(_db.settings).get();
    final insightsShown = await _db.select(_db.insightsShown).get();

    return {
      'schemaVersion': currentSchemaVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'characters': characters.map((c) => _characterToJson(c)).toList(),
      'stats': stats.map((s) => _statToJson(s)).toList(),
      'activityCategories':
          activityCategories.map((c) => _activityCategoryToJson(c)).toList(),
      'activityLogs': activityLogs.map((l) => _activityLogToJson(l)).toList(),
      'xpEvents': xpEvents.map((e) => _xpEventToJson(e)).toList(),
      'quests': quests.map((q) => _questToJson(q)).toList(),
      'questSteps': questSteps.map((s) => _questStepToJson(s)).toList(),
      'achievementUnlocks':
          achievementUnlocks.map((a) => _achievementUnlockToJson(a)).toList(),
      'streakState':
          streakState.map((s) => _streakStateToJson(s)).toList(),
      'wallets': wallets.map((w) => _walletToJson(w)).toList(),
      'moneyCategories':
          moneyCategories.map((c) => _moneyCategoryToJson(c)).toList(),
      'transactions': transactions.map((t) => _transactionToJson(t)).toList(),
      'budgets': budgets.map((b) => _budgetToJson(b)).toList(),
      'settings': settings.map((s) => _settingToJson(s)).toList(),
      'insightsShown': insightsShown
          .map((i) => _insightShownToJson(i))
          .toList(),
    };
  }

  /// Ekspor ke file lokal dan share.
  Future<String?> exportAndShare() async {
    final data = await exportToJson();
    final jsonString = const JsonEncoder.withIndent('  ').convert(data);

    final dir = await getApplicationDocumentsDirectory();
    final timestamp =
        DateTime.now().toIso8601String().replaceAll(':', '-').split('.')[0];
    final filePath = '${dir.path}/naik_level_backup_$timestamp.json';
    final file = File(filePath);
    await file.writeAsString(jsonString);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(filePath)],
        subject: 'Naik Level Backup',
      ),
    );
    return filePath;
  }

  /// Impor dari file JSON dipilih user.
  Future<void> importFromFile() async {
    final fileObj = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );

    if (fileObj == null || fileObj.path == null) return;

    final file = File(fileObj.path!);
    final jsonString = await file.readAsString();
    final data = jsonDecode(jsonString) as Map<String, dynamic>;

    await _validateAndImport(data);
  }

  /// Hapus seluruh data pengguna (dipakai menu "Hapus Semua Data").
  Future<void> clearAllData() async {
    await _db.transaction(() async {
      await _db.delete(_db.insightsShown).go();
      await _db.delete(_db.budgets).go();
      await _db.delete(_db.transactions).go();
      await _db.delete(_db.moneyCategories).go();
      await _db.delete(_db.wallets).go();
      await _db.delete(_db.streakState).go();
      await _db.delete(_db.achievementUnlocks).go();
      await _db.delete(_db.questSteps).go();
      await _db.delete(_db.quests).go();
      await _db.delete(_db.xpEvents).go();
      await _db.delete(_db.activityLogs).go();
      await _db.delete(_db.activityCategories).go();
      await _db.delete(_db.stats).go();
      await _db.delete(_db.settings).go();
      await _db.delete(_db.playerCharacters).go();
    });
  }

  /// Restore langsung dari objek Map (dipakai internal & unit test).
  Future<void> restoreFromJson(Map<String, dynamic> data) async {
    await _validateAndImport(data);
  }

  /// Validasi skema & impor data (overwrite semua tabel).
  Future<void> _validateAndImport(Map<String, dynamic> data) async {
    final version = data['schemaVersion'] as int?;
    if (version == null || version != currentSchemaVersion) {
      throw Exception(
          'Skema backup tidak kompatibel (v$version, dibutuhkan v$currentSchemaVersion)');
    }

    // Clear all tables
    await _db.transaction(() async {
      await _db.delete(_db.insightsShown).go();
      await _db.delete(_db.budgets).go();
      await _db.delete(_db.transactions).go();
      await _db.delete(_db.moneyCategories).go();
      await _db.delete(_db.wallets).go();
      await _db.delete(_db.streakState).go();
      await _db.delete(_db.achievementUnlocks).go();
      await _db.delete(_db.questSteps).go();
      await _db.delete(_db.quests).go();
      await _db.delete(_db.xpEvents).go();
      await _db.delete(_db.activityLogs).go();
      await _db.delete(_db.activityCategories).go();
      await _db.delete(_db.stats).go();
      await _db.delete(_db.settings).go();
      await _db.delete(_db.playerCharacters).go();

      // Import characters
      final charactersData = data['characters'] as List<dynamic>?;
      if (charactersData != null) {
        for (final c in charactersData) {
          await _db.into(_db.playerCharacters).insert(_characterFromJson(c));
        }
      }

      // Import stats
      final statsData = data['stats'] as List<dynamic>?;
      if (statsData != null) {
        for (final s in statsData) {
          await _db.into(_db.stats).insert(_statFromJson(s));
        }
      }

      // Import activity categories
      final categoriesData = data['activityCategories'] as List<dynamic>?;
      if (categoriesData != null) {
        for (final c in categoriesData) {
          await _db.into(_db.activityCategories).insert(_activityCategoryFromJson(c));
        }
      }

      // Import activity logs
      final logsData = data['activityLogs'] as List<dynamic>?;
      if (logsData != null) {
        for (final l in logsData) {
          await _db.into(_db.activityLogs).insert(_activityLogFromJson(l));
        }
      }

      // Import xp events
      final eventsData = data['xpEvents'] as List<dynamic>?;
      if (eventsData != null) {
        for (final e in eventsData) {
          await _db.into(_db.xpEvents).insert(_xpEventFromJson(e));
        }
      }

      // Import quests
      final questsData = data['quests'] as List<dynamic>?;
      if (questsData != null) {
        for (final q in questsData) {
          await _db.into(_db.quests).insert(_questFromJson(q));
        }
      }

      // Import quest steps
      final stepsData = data['questSteps'] as List<dynamic>?;
      if (stepsData != null) {
        for (final s in stepsData) {
          await _db.into(_db.questSteps).insert(_questStepFromJson(s));
        }
      }

      // Import achievement unlocks
      final achievementsData = data['achievementUnlocks'] as List<dynamic>?;
      if (achievementsData != null) {
        for (final a in achievementsData) {
          await _db.into(_db.achievementUnlocks).insert(_achievementUnlockFromJson(a));
        }
      }

      // Import streak state
      final streakData = data['streakState'] as List<dynamic>?;
      if (streakData != null) {
        for (final s in streakData) {
          await _db.into(_db.streakState).insert(_streakStateFromJson(s));
        }
      }

      // Import wallets
      final walletsData = data['wallets'] as List<dynamic>?;
      if (walletsData != null) {
        for (final w in walletsData) {
          await _db.into(_db.wallets).insert(_walletFromJson(w));
        }
      }

      // Import money categories
      final moneyCategoriesData = data['moneyCategories'] as List<dynamic>?;
      if (moneyCategoriesData != null) {
        for (final c in moneyCategoriesData) {
          await _db.into(_db.moneyCategories).insert(_moneyCategoryFromJson(c));
        }
      }

      // Import transactions
      final transactionsData = data['transactions'] as List<dynamic>?;
      if (transactionsData != null) {
        for (final t in transactionsData) {
          await _db.into(_db.transactions).insert(_transactionFromJson(t));
        }
      }

      // Import budgets
      final budgetsData = data['budgets'] as List<dynamic>?;
      if (budgetsData != null) {
        for (final b in budgetsData) {
          await _db.into(_db.budgets).insert(_budgetFromJson(b));
        }
      }

      // Import settings
      final settingsData = data['settings'] as List<dynamic>?;
      if (settingsData != null) {
        for (final s in settingsData) {
          await _db.into(_db.settings).insert(_settingFromJson(s));
        }
      }

      // Import insights shown
      final insightsData = data['insightsShown'] as List<dynamic>?;
      if (insightsData != null) {
        for (final i in insightsData) {
          await _db.into(_db.insightsShown).insert(_insightShownFromJson(i));
        }
      }
    });
  }

  // Serialization helpers
  Map<String, dynamic> _characterToJson(PlayerCharacter c) => {
        'id': c.id,
        'name': c.name,
        'avatarId': c.avatarId,
        'createdAt': c.createdAt.toIso8601String(),
      };

  PlayerCharactersCompanion _characterFromJson(dynamic json) =>
      PlayerCharactersCompanion.insert(
        id: Value(json['id'] as int),
        name: json['name'] as String,
        avatarId: json['avatarId'] as int,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  Map<String, dynamic> _statToJson(Stat s) => {
        'statKey': s.statKey,
        'totalXp': s.totalXp,
        'level': s.level,
      };

  StatsCompanion _statFromJson(dynamic json) => StatsCompanion.insert(
        statKey: json['statKey'] as String,
        totalXp: Value(json['totalXp'] as int),
        level: Value(json['level'] as int),
      );

  Map<String, dynamic> _activityCategoryToJson(ActivityCategoryRow c) => {
        'id': c.id,
        'name': c.name,
        'statKey': c.statKey,
        'xpRate': c.xpRate,
        'icon': c.icon,
        'isCustom': c.isCustom,
      };

  ActivityCategoriesCompanion _activityCategoryFromJson(dynamic json) =>
      ActivityCategoriesCompanion.insert(
        id: Value(json['id'] as int),
        name: json['name'] as String,
        statKey: json['statKey'] as String,
        xpRate: json['xpRate'] as double,
        icon: json['icon'] as String,
        isCustom: Value(json['isCustom'] as bool),
      );

  Map<String, dynamic> _activityLogToJson(ActivityLogRow l) => {
        'id': l.id,
        'categoryId': l.categoryId,
        'durationMin': l.durationMin,
        'difficulty': l.difficulty,
        'note': l.note,
        'loggedAt': l.loggedAt.toIso8601String(),
        'createdAt': l.createdAt.toIso8601String(),
      };

  ActivityLogsCompanion _activityLogFromJson(dynamic json) =>
      ActivityLogsCompanion.insert(
        id: Value(json['id'] as int),
        categoryId: json['categoryId'] as int,
        durationMin: json['durationMin'] as int,
        difficulty: json['difficulty'] as String,
        note: Value(json['note'] as String?),
        loggedAt: DateTime.parse(json['loggedAt'] as String),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  Map<String, dynamic> _xpEventToJson(XpEvent e) => {
        'id': e.id,
        'statKey': e.statKey,
        'amount': e.amount,
        'sourceType': e.sourceType,
        'sourceId': e.sourceId,
        'occurredOn': e.occurredOn,
        'createdAt': e.createdAt.toIso8601String(),
      };

  XpEventsCompanion _xpEventFromJson(dynamic json) => XpEventsCompanion.insert(
        id: Value(json['id'] as int),
        statKey: json['statKey'] as String,
        amount: json['amount'] as int,
        sourceType: json['sourceType'] as String,
        sourceId: Value(json['sourceId'] as int?),
        occurredOn: json['occurredOn'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  Map<String, dynamic> _questToJson(QuestRow q) => {
        'id': q.id,
        'title': q.title,
        'questType': q.questType,
        'statKey': q.statKey,
        'rewardXp': q.rewardXp,
        'deadline': q.deadline?.toIso8601String(),
        'doneOn': q.doneOn?.toIso8601String(),
        'templateId': q.templateId,
      };

  QuestsCompanion _questFromJson(dynamic json) => QuestsCompanion.insert(
        id: Value(json['id'] as int),
        title: json['title'] as String,
        questType: json['questType'] as String,
        statKey: json['statKey'] as String,
        rewardXp: json['rewardXp'] as int,
        deadline: Value(json['deadline'] != null
            ? DateTime.parse(json['deadline'] as String)
            : null),
        doneOn: Value(
            json['doneOn'] != null ? DateTime.parse(json['doneOn'] as String) : null),
        templateId: Value(json['templateId'] as String?),
      );

  Map<String, dynamic> _questStepToJson(QuestStepRow s) => {
        'id': s.id,
        'questId': s.questId,
        'stepIndex': s.stepIndex,
        'title': s.title,
        'done': s.done,
      };

  QuestStepsCompanion _questStepFromJson(dynamic json) =>
      QuestStepsCompanion.insert(
        id: Value(json['id'] as int),
        questId: json['questId'] as int,
        stepIndex: json['stepIndex'] as int,
        title: json['title'] as String,
        done: Value(json['done'] as bool),
      );

  Map<String, dynamic> _achievementUnlockToJson(AchievementUnlock a) => {
        'achievementId': a.achievementId,
        'unlockedAt': a.unlockedAt.toIso8601String(),
      };

  AchievementUnlocksCompanion _achievementUnlockFromJson(dynamic json) =>
      AchievementUnlocksCompanion.insert(
        achievementId: json['achievementId'] as String,
        unlockedAt: DateTime.parse(json['unlockedAt'] as String),
      );

  Map<String, dynamic> _streakStateToJson(StreakStateData s) => {
        'id': s.id,
        'currentDays': s.currentDays,
        'lastRecordedDate': s.lastRecordedDate?.toIso8601String(),
        'unusedFreezes': s.unusedFreezes,
        'lastFreezeWeek': s.lastFreezeWeek,
      };

  StreakStateCompanion _streakStateFromJson(dynamic json) =>
      StreakStateCompanion.insert(
        id: Value(json['id'] as int),
        currentDays: Value(json['currentDays'] as int),
        lastRecordedDate: Value(json['lastRecordedDate'] != null
            ? DateTime.parse(json['lastRecordedDate'] as String)
            : null),
        unusedFreezes: Value(json['unusedFreezes'] as int),
        lastFreezeWeek: Value(json['lastFreezeWeek'] as int),
      );

  Map<String, dynamic> _walletToJson(WalletRow w) => {
        'id': w.id,
        'name': w.name,
        'type': w.type,
        'initialBalance': w.initialBalance,
        'icon': w.icon,
      };

  WalletsCompanion _walletFromJson(dynamic json) => WalletsCompanion.insert(
        id: Value(json['id'] as int),
        name: json['name'] as String,
        type: json['type'] as String,
        initialBalance: Value(json['initialBalance'] as int),
        icon: json['icon'] as String,
      );

  Map<String, dynamic> _moneyCategoryToJson(MoneyCategoryRow c) => {
        'id': c.id,
        'name': c.name,
        'kind': c.kind,
        'icon': c.icon,
        'isCustom': c.isCustom,
      };

  MoneyCategoriesCompanion _moneyCategoryFromJson(dynamic json) =>
      MoneyCategoriesCompanion.insert(
        id: Value(json['id'] as int),
        name: json['name'] as String,
        kind: json['kind'] as String,
        icon: json['icon'] as String,
        isCustom: Value(json['isCustom'] as bool),
      );

  Map<String, dynamic> _transactionToJson(MoneyTransactionRow t) => {
        'id': t.id,
        'kind': t.kind,
        'amount': t.amount,
        'categoryId': t.categoryId,
        'walletId': t.walletId,
        'toWalletId': t.toWalletId,
        'note': t.note,
        'occurredAt': t.occurredAt.toIso8601String(),
        'createdAt': t.createdAt.toIso8601String(),
      };

  TransactionsCompanion _transactionFromJson(dynamic json) =>
      TransactionsCompanion.insert(
        id: Value(json['id'] as int),
        kind: json['kind'] as String,
        amount: json['amount'] as int,
        categoryId: json['categoryId'] as int,
        walletId: json['walletId'] as int,
        toWalletId: Value(json['toWalletId'] as int?),
        note: Value(json['note'] as String?),
        occurredAt: DateTime.parse(json['occurredAt'] as String),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  Map<String, dynamic> _budgetToJson(BudgetRow b) => {
        'id': b.id,
        'categoryId': b.categoryId,
        'month': b.month,
        'limitAmount': b.limitAmount,
      };

  BudgetsCompanion _budgetFromJson(dynamic json) => BudgetsCompanion.insert(
        id: Value(json['id'] as int),
        categoryId: json['categoryId'] as int,
        month: json['month'] as String,
        limitAmount: json['limitAmount'] as int,
      );

  Map<String, dynamic> _settingToJson(Setting s) => {
        'key': s.key,
        'value': s.value,
      };

  SettingsCompanion _settingFromJson(dynamic json) => SettingsCompanion.insert(
        key: json['key'] as String,
        value: json['value'] as String,
      );

  Map<String, dynamic> _insightShownToJson(InsightsShownData i) => {
        'ruleKey': i.ruleKey,
        'shownAt': i.shownAt.toIso8601String(),
      };

  InsightsShownCompanion _insightShownFromJson(dynamic json) =>
      InsightsShownCompanion.insert(
        ruleKey: json['ruleKey'] as String,
        shownAt: DateTime.parse(json['shownAt'] as String),
      );
}
