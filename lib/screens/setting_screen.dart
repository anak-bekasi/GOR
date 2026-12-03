import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../features/auth/presentation/auth_controller.dart';
import '../core/settings/settings_providers.dart';
import '../core/theme/app_tokens.dart';
import '../l10n/app_localizations.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _loadingVersion = false;
  String _version = '1.0.0';
  String? _versionError;

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    setState(() => _loadingVersion = true);
    try {
      final info = await PackageInfo.fromPlatform();
      if (mounted) {
        setState(() {
          _version = info.version;
          _versionError = null;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() => _versionError = 'Gagal memuat versi aplikasi: $error');
      }
    } finally {
      if (mounted) setState(() => _loadingVersion = false);
    }
  }

  Future<void> _setNotification(bool value) async {
    final preferences = ref.read(sharedPreferencesProvider);
    await saveNotifications(preferences, value);
    ref.read(notificationsProvider.notifier).state = value;
  }

  Future<void> _setDarkMode(bool value) async {
    final preferences = ref.read(sharedPreferencesProvider);
    await saveDarkMode(preferences, value);
    ref.read(darkModeProvider.notifier).state = value;
  }

  Future<void> _setLanguage(String code) async {
    final preferences = ref.read(sharedPreferencesProvider);
    await saveLanguage(preferences, code);
    ref.read(localeProvider.notifier).state = Locale(code);
  }

  Future<void> _showLanguageDialog() async {
    final strings = AppLocalizations.of(context);
    final selected = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        final locale = ref.read(localeProvider);
        return SimpleDialog(
          title: Text(strings.chooseLanguage),
          children: [
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, 'id'),
              child: Row(
                children: [
                  const Expanded(child: Text('Indonesia')),
                  if (locale.languageCode == 'id')
                    const Icon(Icons.check, color: AppColors.primary),
                ],
              ),
            ),
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, 'en'),
              child: Row(
                children: [
                  const Expanded(child: Text('English')),
                  if (locale.languageCode == 'en')
                    const Icon(Icons.check, color: AppColors.primary),
                ],
              ),
            ),
          ],
        );
      },
    );
    if (selected != null) await _setLanguage(selected);
  }

  void _showAbout() {
    final strings = AppLocalizations.of(context);
    showAboutDialog(
      context: context,
      applicationName: 'GOR Booking',
      applicationVersion: _loadingVersion ? strings.loading : _version,
      applicationIcon: const CircleAvatar(
        backgroundColor: AppColors.primary,
        child: Icon(Icons.sports_basketball, color: Colors.white),
      ),
      children: [
        Text(strings.aboutDescription),
        if (_versionError != null) Text(_versionError!),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).asData?.value;
    final notifications = ref.watch(notificationsProvider);
    final darkMode = ref.watch(darkModeProvider);
    final locale = ref.watch(localeProvider);
    final strings = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xff9251d7),
        foregroundColor: Colors.white,
        title: Text(strings.settings),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 10),
        children: [
          if (user?.isAdmin ?? false) ...[
            ListTile(
              leading: const Icon(Icons.sports_basketball),
              title: Text(strings.adminManageGors),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => context.push('/admin/gors'),
            ),
            const Divider(),
          ],
          SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
            title: Text(strings.notifications),
            value: notifications,
            activeTrackColor: Colors.green,
            onChanged: _setNotification,
          ),
          const Divider(),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: Text(strings.darkMode),
            value: darkMode,
            onChanged: _setDarkMode,
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(strings.language),
            subtitle: Text(
              locale.languageCode == 'id' ? 'Indonesia' : 'English',
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: _showLanguageDialog,
          ),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: Text(strings.changePassword),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => context.push('/profile/edit'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(strings.about),
            subtitle: Text(_versionError ?? 'Versi $_version'),
            onTap: _showAbout,
          ),
        ],
      ),
    );
  }
}
