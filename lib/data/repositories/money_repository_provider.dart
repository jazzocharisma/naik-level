import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:naik_level/data/db/database_provider.dart';
import 'package:naik_level/data/repositories/money_repository.dart';

final moneyRepositoryProvider = Provider<MoneyRepository>((ref) {
  return MoneyRepository(ref.watch(appDatabaseProvider));
});
