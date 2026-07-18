import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../services/auth_service.dart';
import '../services/locale_service.dart';
import '../services/theme_service.dart';
import '../widgets/app_avatar.dart';
import 'profile_edit_screen.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final user = auth.currentUser;
    final scheme = Theme.of(context).colorScheme;

    if (user == null) return const SizedBox.shrink();

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('profile'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  AppAvatar(imageUrl: user.imageUrl, initials: user.initials, radius: 48),
                  const SizedBox(height: 14),
                  Text(
                    user.name,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text('@${user.username}', style: TextStyle(color: scheme.onSurfaceVariant)),
                  if (user.email != null && user.email!.trim().isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(user.email!, style: TextStyle(color: scheme.onSurfaceVariant)),
                  ],
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const ProfileEditScreen()),
                        );
                      },
                      icon: const Icon(Icons.edit_rounded),
                      label: Text(context.tr('editProfile')),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(context.tr('settings'), style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                Consumer<ThemeService>(
                  builder: (context, themeService, _) => SwitchListTile(
                    value: themeService.isDark,
                    onChanged: (v) => themeService.setDark(v),
                    secondary: const Icon(Icons.dark_mode_outlined),
                    title: Text(context.tr('darkMode')),
                  ),
                ),
                const Divider(height: 1),
                Consumer<LocaleService>(
                  builder: (context, localeService, _) => ListTile(
                    leading: const Icon(Icons.language_rounded),
                    title: Text(context.tr('language')),
                    trailing: SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'en', label: Text('EN')),
                        ButtonSegment(value: 'ar', label: Text('AR')),
                      ],
                      selected: {localeService.locale.languageCode},
                      onSelectionChanged: (selection) {
                        localeService.setLocale(selection.first);
                      },
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.phone_outlined),
                  title: Text(context.tr('phone')),
                  subtitle: Text((user.phone == null || user.phone!.trim().isEmpty) ? context.tr('notSet') : user.phone!),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: ListTile(
              leading: Icon(Icons.logout_rounded, color: scheme.error),
              title: Text(context.tr('logOut'), style: TextStyle(color: scheme.error, fontWeight: FontWeight.w600)),
              onTap: () => _confirmLogout(context),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('logOut')),
        content: Text(context.tr('logOutConfirm')),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(context.tr('cancel'))),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.read<AuthService>().logout();
            },
            child: Text(context.tr('logOut'), style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        ],
      ),
    );
  }
}
