import 'package:equatable/equatable.dart';

class AuthUser extends Equatable {
  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.avatarPath,
  });

  final int id;
  final String name;
  final String email;
  final String phone;
  final String role;
  final String? avatarPath;

  bool get isAdmin => role == 'admin';

  @override
  List<Object?> get props => [id, name, email, phone, role, avatarPath];
}
