import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_view_model.dart';
import '../../auth/models/player.dart';
import '../../auth/repositories/auth_repository.dart';
import '../viewmodels/settings_view_model.dart';

/// Settings: theme, game options, notifications, account and about.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  // Kept while the page is open, also when the phone turns.
  final viewModel = SettingsViewModel();

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose(); // always last
  }

  /// Opens a dialog with the 4 levels; the tapped one comes back from pop.
  Future<void> _pickDifficulty() async {
    final String? choice = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Default difficulty'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final level in SettingsViewModel.difficulties)
              ListTile(
                title: Text(level),
                trailing: level == viewModel.defaultDifficulty
                    ? const Icon(Icons.check_rounded)
                    : null,
                onTap: () => Navigator.pop(context, level),
              ),
          ],
        ),
      ),
    );
    // null = closed without choosing (tapped outside).
    if (choice != null) viewModel.setDefaultDifficulty(choice);
  }

  /// Asks first; goes to Login only if the user taps "Log out".
  Future<void> _logOut() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will need to log in again to play.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await context.read<AuthRepository>().signOut();
    if (!mounted) return; // the page may be gone after the wait
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeViewModel themeVm = context.watch<ThemeViewModel>();
    // null only if nobody is signed in (shown as a guest).
    final Player? player = context.read<AuthRepository>().currentPlayer;
    final spacing = context.spacing;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      // Wide screens: the list stays in the middle, at most 640 wide.
      // Phones are narrower than 640, so there it is just full width.
      body: Center(
        child: SizedBox(
          width: 640,
          child: ListenableBuilder(
            listenable: viewModel,
            builder: (context, child) {
              return ListView(
                padding: EdgeInsets.symmetric(vertical: spacing.sm),
                children: [
                  _header('Appearance'),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: spacing.md),
                    child: SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment(
                          value: ThemeMode.light,
                          icon: Icon(Icons.light_mode_rounded),
                          label: Text('Light'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.system,
                          icon: Icon(Icons.brightness_auto_rounded),
                          label: Text('System'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          icon: Icon(Icons.dark_mode_rounded),
                          label: Text('Dark'),
                        ),
                      ],
                      selected: {themeVm.mode},
                      onSelectionChanged: (selection) =>
                          themeVm.setMode(selection.first),
                    ),
                  ),

                  _header('Game'),
                  _switchTile(
                    Icons.volume_up_rounded,
                    'Sound effects',
                    viewModel.soundEffects,
                    viewModel.setSoundEffects,
                  ),
                  _switchTile(
                    Icons.record_voice_over_rounded,
                    'Read questions aloud',
                    viewModel.readAloud,
                    viewModel.setReadAloud,
                  ),
                  ListTile(
                    leading: const Icon(Icons.tune_rounded),
                    title: const Text('Default difficulty'),
                    trailing: Text(viewModel.defaultDifficulty),
                    onTap: _pickDifficulty,
                  ),

                  _header('Notifications'),
                  _switchTile(
                    Icons.sports_kabaddi_rounded,
                    'Challenge received',
                    viewModel.notifyChallenge,
                    viewModel.setNotifyChallenge,
                  ),
                  _switchTile(
                    Icons.emoji_events_rounded,
                    'Challenge results',
                    viewModel.notifyResults,
                    viewModel.setNotifyResults,
                  ),
                  _switchTile(
                    Icons.today_rounded,
                    'Daily challenge reminder',
                    viewModel.notifyDaily,
                    viewModel.setNotifyDaily,
                  ),
                  _switchTile(
                    Icons.local_fire_department_rounded,
                    'Streak about to end',
                    viewModel.notifyStreak,
                    viewModel.setNotifyStreak,
                  ),

                  _header('Account'),
                  ListTile(
                    leading: const Icon(Icons.person_rounded),
                    title: Text(player?.nickname ?? 'Guest'),
                    subtitle: Text(player?.email ?? 'Playing as a guest'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.edit_rounded),
                    title: const Text('Edit profile'),
                    onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Coming soon')),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.logout_rounded),
                    title: const Text('Log out'),
                    iconColor: context.colors.error,
                    textColor: context.colors.error,
                    onTap: _logOut,
                  ),

                  _header('About'),
                  const ListTile(
                    leading: Icon(Icons.info_rounded),
                    title: Text(AppStrings.appName),
                    subtitle: Text('Version 1.0.0'),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// A small pink section title.
  Widget _header(String title) {
    final spacing = context.spacing;

    return Padding(
      padding: EdgeInsets.fromLTRB(spacing.md, spacing.lg, spacing.md, spacing.sm),
      child: Text(
        title,
        style: context.textStyles.titleSmall?.copyWith(
          color: context.colors.primary,
        ),
      ),
    );
  }

  /// One settings line with an on/off switch on the right.
  Widget _switchTile(
    IconData icon,
    String title,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: Switch(value: value, onChanged: onChanged),
      onTap: () => onChanged(!value), // tapping the line flips it too
    );
  }
}
