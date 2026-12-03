import 'package:sqflite/sqflite.dart';

abstract final class DatabaseMigrations {
  static Future<void> createV1(Transaction txn) async {
    await txn.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        phone TEXT NOT NULL DEFAULT '',
        password_hash TEXT NOT NULL,
        salt TEXT NOT NULL,
        role TEXT NOT NULL DEFAULT 'user',
        avatar_path TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await txn.execute('''
      CREATE TABLE gors(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        sport_category TEXT NOT NULL,
        address TEXT NOT NULL,
        description TEXT NOT NULL,
        price_per_hour INTEGER NOT NULL,
        open_hour INTEGER NOT NULL,
        close_hour INTEGER NOT NULL,
        rating REAL NOT NULL DEFAULT 0,
        cover_image_url TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await txn.execute('''
      CREATE TABLE gor_images(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        gor_id INTEGER NOT NULL,
        image_url TEXT NOT NULL,
        FOREIGN KEY(gor_id) REFERENCES gors(id) ON DELETE CASCADE
      )
    ''');

    await txn.execute('''
      CREATE TABLE gor_facilities(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        gor_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        FOREIGN KEY(gor_id) REFERENCES gors(id) ON DELETE CASCADE
      )
    ''');

    await txn.execute('''
      CREATE TABLE bookings(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        gor_id INTEGER NOT NULL,
        booking_date TEXT NOT NULL,
        start_hour INTEGER NOT NULL,
        duration_hours INTEGER NOT NULL,
        total_price INTEGER NOT NULL,
        status TEXT NOT NULL DEFAULT 'active',
        created_at TEXT NOT NULL,
        FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE,
        FOREIGN KEY(gor_id) REFERENCES gors(id) ON DELETE CASCADE
      )
    ''');

    await txn.execute('''
      CREATE TABLE favorites(
        user_id INTEGER NOT NULL,
        gor_id INTEGER NOT NULL,
        PRIMARY KEY(user_id, gor_id),
        FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE,
        FOREIGN KEY(gor_id) REFERENCES gors(id) ON DELETE CASCADE
      )
    ''');

    await txn.execute(
      'CREATE INDEX idx_gors_category_price ON gors(sport_category, price_per_hour)',
    );
    await txn.execute(
      'CREATE INDEX idx_gor_images_gor ON gor_images(gor_id)',
    );
    await txn.execute(
      'CREATE INDEX idx_gor_facilities_gor ON gor_facilities(gor_id)',
    );
    await txn.execute(
      'CREATE INDEX idx_bookings_gor_date_slot ON bookings(gor_id, booking_date, start_hour)',
    );
    await txn.execute(
      'CREATE INDEX idx_bookings_user_status ON bookings(user_id, status)',
    );
  }

  static Future<void> upgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 1 && newVersion >= 1) {
      await db.transaction((txn) async {
        await createV1(txn);
      });
    }
  }
}
