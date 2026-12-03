import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import 'database_helper.dart';

final databaseProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper.instance;
});

final databaseAsyncProvider = FutureProvider<Database>((ref) async {
  return ref.watch(databaseProvider).database;
});
