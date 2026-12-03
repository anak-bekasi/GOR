import 'package:flutter_test/flutter_test.dart';
import 'package:gor_booking/core/database/database_helper.dart';
import 'package:gor_booking/features/auth/data/auth_repository_impl.dart';
import 'package:gor_booking/features/auth/data/password_hasher.dart';
import 'package:gor_booking/features/auth/domain/auth_exception.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Database database;
  late AuthRepositoryImpl repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    database = await openDatabase(
      inMemoryDatabasePath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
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
      },
    );
    repository = AuthRepositoryImpl(
      databaseHelper: _TestDatabaseHelper(database),
      preferences: preferences,
    );
  });

  tearDown(() async {
    await database.close();
  });

  test('registers, authenticates, updates and removes a user', () async {
    final user = await repository.register(
      name: 'Rani',
      email: 'RANI@example.com',
      phone: '081234567890',
      password: 'Password123',
    );

    expect(user.email, 'rani@example.com');
    expect(user.role, 'user');
    expect(await repository.getCurrentUser(), user);

    final row = (await database.query('users')).single;
    expect(row['password_hash'], isNot('Password123'));
    expect(
      row['password_hash'],
      PasswordHasher.hash('Password123', row['salt']! as String),
    );

    await expectLater(
      repository.register(
        name: 'Duplicate',
        email: 'rani@example.com',
        phone: '081234567890',
        password: 'Password123',
      ),
      throwsA(isA<AuthException>()),
    );

    final updated = await repository.updateProfile(
      userId: user.id,
      name: 'Rani Putri',
      email: 'rani.putri@example.com',
      phone: '081234567891',
    );
    expect(updated.name, 'Rani Putri');
    expect(updated.email, 'rani.putri@example.com');
    expect(updated.phone, '081234567891');

    await expectLater(
      repository.login('rani.putri@example.com', 'wrong-password'),
      throwsA(isA<AuthException>()),
    );
    final loggedIn = await repository.login(
      'rani.putri@example.com',
      'Password123',
    );
    expect(loggedIn.id, user.id);

    await expectLater(
      repository.changePassword(
        userId: user.id,
        currentPassword: 'wrong-password',
        newPassword: 'NewPassword123',
      ),
      throwsA(isA<AuthException>()),
    );
    await repository.changePassword(
      userId: user.id,
      currentPassword: 'Password123',
      newPassword: 'NewPassword123',
    );
    await expectLater(
      repository.login('rani.putri@example.com', 'Password123'),
      throwsA(isA<AuthException>()),
    );
    expect(
      (await repository.login(
        'rani.putri@example.com',
        'NewPassword123',
      ))
          .id,
      user.id,
    );

    await repository.deleteAccount(user.id);
    expect(await repository.getCurrentUser(), isNull);
    expect(await database.query('users'), isEmpty);
  });
}

class _TestDatabaseHelper implements DatabaseHelper {
  _TestDatabaseHelper(this._database);

  final Database _database;

  @override
  Future<Database> get database async => _database;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
