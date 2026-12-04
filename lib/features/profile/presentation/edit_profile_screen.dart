import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../../auth/domain/auth_exception.dart';
import '../../auth/presentation/auth_controller.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _profileFormKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmationController = TextEditingController();

  bool _profileLoaded = false;
  bool _savingProfile = false;
  bool _savingPassword = false;
  String? _profileError;
  String? _passwordError;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_profileLoaded) return;
    final user = ref.read(authControllerProvider).asData?.value;
    if (user == null) return;
    _nameController.text = user.name;
    _emailController.text = user.email;
    _phoneController.text = user.phone;
    _profileLoaded = true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_profileFormKey.currentState!.validate()) return;
    setState(() {
      _savingProfile = true;
      _profileError = null;
    });
    try {
      await ref.read(authControllerProvider.notifier).updateProfile(
            name: _nameController.text,
            email: _emailController.text,
            phone: _phoneController.text,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil berhasil disimpan')),
        );
        context.pop();
      }
    } on AuthException catch (error) {
      if (mounted) setState(() => _profileError = error.message);
    } catch (error) {
      if (mounted) {
        setState(() => _profileError = 'Gagal menyimpan profil: $error');
      }
    } finally {
      if (mounted) setState(() => _savingProfile = false);
    }
  }

  String? _validateCurrentPassword(String? value) {
    if (_currentPasswordController.text.isEmpty &&
        _newPasswordController.text.isEmpty &&
        _confirmationController.text.isEmpty) {
      return null;
    }
    return Validators.required(value, 'Password saat ini');
  }

  String? _validateNewPassword(String? value) {
    if (_currentPasswordController.text.isEmpty &&
        _newPasswordController.text.isEmpty &&
        _confirmationController.text.isEmpty) {
      return null;
    }
    return Validators.password(value);
  }

  String? _validatePasswordConfirmation(String? value) {
    if (_currentPasswordController.text.isEmpty &&
        _newPasswordController.text.isEmpty &&
        _confirmationController.text.isEmpty) {
      return null;
    }
    return Validators.passwordConfirmation(value, _newPasswordController.text);
  }

  Future<void> _changePassword() async {
    final anyPasswordEntered = _currentPasswordController.text.isNotEmpty ||
        _newPasswordController.text.isNotEmpty ||
        _confirmationController.text.isNotEmpty;
    if (!anyPasswordEntered) {
      setState(() => _passwordError = 'Isi semua kolom untuk ubah password');
      return;
    }
    if (!_passwordFormKey.currentState!.validate()) return;

    setState(() {
      _savingPassword = true;
      _passwordError = null;
    });
    try {
      await ref.read(authControllerProvider.notifier).changePassword(
            currentPassword: _currentPasswordController.text,
            newPassword: _newPasswordController.text,
          );
      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmationController.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password berhasil diubah')),
        );
      }
    } on AuthException catch (error) {
      if (mounted) setState(() => _passwordError = error.message);
    } catch (error) {
      if (mounted) {
        setState(() => _passwordError = 'Gagal mengubah password: $error');
      }
    } finally {
      if (mounted) setState(() => _savingPassword = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).asData?.value;
    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profil')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const CircleAvatar(
            radius: 42,
            backgroundColor: AppColors.primary,
            child: Icon(Icons.person, color: Colors.white, size: 44),
          ),
          const SizedBox(height: AppSpacing.lg),
          Form(
            key: _profileFormKey,
            child: Column(
              children: [
                AppTextField(
                  controller: _nameController,
                  label: 'Nama Lengkap',
                  prefixIcon: Icons.person_outline,
                  validator: (value) =>
                      Validators.required(value, 'Nama lengkap'),
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: _emailController,
                  label: 'Email',
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: _phoneController,
                  label: 'Nomor Telepon',
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: Validators.phoneIndonesia,
                ),
                if (_profileError != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  _InlineError(_profileError!),
                ],
                const SizedBox(height: AppSpacing.md),
                PrimaryButton(
                  label: 'SIMPAN PROFIL',
                  onPressed: _saveProfile,
                  loading: _savingProfile,
                  backgroundColor: Colors.green,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'Ubah Password',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppSpacing.md),
          Form(
            key: _passwordFormKey,
            child: Column(
              children: [
                AppTextField(
                  controller: _currentPasswordController,
                  label: 'Password Saat Ini',
                  prefixIcon: Icons.lock_outline,
                  obscureText: true,
                  validator: _validateCurrentPassword,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: _newPasswordController,
                  label: 'Password Baru',
                  prefixIcon: Icons.lock_reset_outlined,
                  obscureText: true,
                  validator: _validateNewPassword,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: _confirmationController,
                  label: 'Konfirmasi Password Baru',
                  prefixIcon: Icons.lock_outline,
                  obscureText: true,
                  validator: _validatePasswordConfirmation,
                ),
                if (_passwordError != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  _InlineError(_passwordError!),
                ],
                const SizedBox(height: AppSpacing.md),
                PrimaryButton(
                  label: 'UBAH PASSWORD',
                  onPressed: _changePassword,
                  loading: _savingPassword,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        message,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
    );
  }
}
