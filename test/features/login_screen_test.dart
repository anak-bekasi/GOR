import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gor_booking/features/auth/domain/auth_exception.dart';
import 'package:gor_booking/features/auth/domain/auth_repository.dart';
import 'package:gor_booking/features/auth/domain/auth_user.dart';
import 'package:gor_booking/features/auth/presentation/auth_controller.dart';
import 'package:gor_booking/features/auth/presentation/login_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('validates email and logs in successfully', (tester) async {
    final repository = _FakeAuthRepository();
    final router = GoRouter(
      initialLocation: '/login',
      routes: [
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/home',
          builder: (context, state) =>
              const Scaffold(body: Text('Login berhasil')),
        ),
      ],
    );
    addTearDown(() async {
      router.dispose();
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'email-salah');
    await tester.enterText(fields.at(1), 'Password123');
    await tester.tap(find.text('LOGIN'));
    await tester.pumpAndSettle();
    expect(find.text('Format email tidak valid'), findsOneWidget);

    await tester.enterText(fields.at(0), 'rani@example.com');
    await tester.tap(find.text('LOGIN'));
    await tester.pumpAndSettle();

    expect(find.text('Login berhasil'), findsOneWidget);
  });
}

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<AuthUser> login(String email, String password) async {
    if (email != 'rani@example.com' || password != 'Password123') {
      throw const AuthException('Email atau password salah');
    }
    return const AuthUser(
      id: 1,
      name: 'Rani',
      email: 'rani@example.com',
      phone: '081234567890',
      role: 'user',
    );
  }

  @override
  Future<AuthUser?> getCurrentUser() async => null;

  @override
  Future<AuthUser> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async =>
      throw UnimplementedError();

  @override
  Future<AuthUser> updateProfile({
    required int userId,
    required String name,
    required String email,
    required String phone,
  }) async =>
      throw UnimplementedError();

  @override
  Future<void> changePassword({
    required int userId,
    required String currentPassword,
    required String newPassword,
  }) async =>
      throw UnimplementedError();

  @override
  Future<void> deleteAccount(int userId) async {}

  @override
  Future<void> logout() async {}
}
