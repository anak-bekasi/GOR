import 'auth_user.dart';

abstract interface class AuthRepository {
  Future<AuthUser?> getCurrentUser();
  Future<AuthUser> login(String email, String password);
  Future<AuthUser> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  });
  Future<AuthUser> updateProfile({
    required int userId,
    required String name,
    required String email,
    required String phone,
  });
  Future<void> changePassword({
    required int userId,
    required String currentPassword,
    required String newPassword,
  });
  Future<void> deleteAccount(int userId);
  Future<void> logout();
}
