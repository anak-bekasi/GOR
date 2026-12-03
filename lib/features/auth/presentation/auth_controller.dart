import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/database/database_helper.dart';
import '../data/auth_repository_impl.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_user.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw StateError('SharedPreferences must be initialized in main()');
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    databaseHelper: DatabaseHelper.instance,
    preferences: ref.watch(sharedPreferencesProvider),
  );
});

final authControllerProvider =
    AsyncNotifierProvider<AuthController, AuthUser?>(AuthController.new);

class AuthController extends AsyncNotifier<AuthUser?> {
  late AuthRepository _repository;

  @override
  Future<AuthUser?> build() {
    _repository = ref.watch(authRepositoryProvider);
    return _repository.getCurrentUser();
  }

  Future<void> login(String email, String password) async {
    state = AsyncData(await _repository.login(email, password));
  }

  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    state = AsyncData(
      await _repository.register(
        name: name,
        email: email,
        phone: phone,
        password: password,
      ),
    );
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    required String phone,
  }) async {
    final user = _requireUser();
    state = AsyncData(
      await _repository.updateProfile(
        userId: user.id,
        name: name,
        email: email,
        phone: phone,
      ),
    );
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    final user = _requireUser();
    return _repository.changePassword(
      userId: user.id,
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }

  Future<void> logout() async {
    await _repository.logout();
    state = const AsyncData(null);
  }

  Future<void> deleteAccount() async {
    final user = _requireUser();
    await _repository.deleteAccount(user.id);
    state = const AsyncData(null);
  }

  AuthUser _requireUser() {
    final user = state.requireValue;
    if (user == null) {
      throw StateError('Tidak ada sesi pengguna aktif');
    }
    return user;
  }
}
