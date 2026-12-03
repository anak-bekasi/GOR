import 'dart:async';

import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../constants/app_constants.dart';
import 'database_migrations.dart';
import 'database_seeder.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _open();
    return _database!;
  }

  Future<Database> _open() async {
    final databasePath = await getDatabasesPath();
    final filePath = path.join(databasePath, AppConstants.databaseName);

    return openDatabase(
      filePath,
      version: AppConstants.databaseVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.transaction((txn) async {
          await DatabaseMigrations.createV1(txn);
          await DatabaseSeeder.seed(txn);
        });
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        await DatabaseMigrations.upgrade(db, oldVersion, newVersion);
      },
    );
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }

  Future<void> deleteDatabaseFile() async {
    await close();
    final databasePath = await getDatabasesPath();
    await deleteDatabase(path.join(databasePath, AppConstants.databaseName));
  }
}
