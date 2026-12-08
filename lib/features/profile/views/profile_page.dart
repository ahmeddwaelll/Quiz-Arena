import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/responsive/responsive_layout.dart';
import '../../../core/theme/app_theme.dart';
import '../viewmodels/profile_view_model.dart';
import 'widgets/challenges_section.dart';
import 'widgets/match_history_section.dart';
import 'widgets/profile_overview.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final sectionGap = SizedBox(height: spacing.lg);

    return ChangeNotifierProvider(
      create: (_) => ProfileViewModel(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Profile'),
          actions: [
            IconButton(
              tooltip: 'Settings',
              icon: const Icon(Icons.settings_rounded),
              // Replace this feedback with AppRoutes.settings once it is wired.
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Settings coming soon')),
              ),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing.md),
            child: ResponsiveLayout(
              phone: ListView(
                padding: EdgeInsets.symmetric(vertical: spacing.md),
                children: [
                  const ProfileOverview(),
                  sectionGap,
                  const ChallengesSection(),
                  sectionGap,
                  const MatchHistorySection(),
                ],
              ),
              wide: Row(
                children: [
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.symmetric(vertical: spacing.md),
                      children: const [ProfileOverview()],
                    ),
                  ),
                  SizedBox(width: spacing.lg),
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.symmetric(vertical: spacing.md),
                      children: [
                        const ChallengesSection(),
                        sectionGap,
                        const MatchHistorySection(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
