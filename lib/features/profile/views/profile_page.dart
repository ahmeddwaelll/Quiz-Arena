import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/responsive/responsive_layout.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../viewmodels/profile_view_model.dart';
import 'widgets/accuracy_chart.dart';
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
              onPressed: () => context.push(AppRoutes.settings),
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
                  const AccuracyChart(),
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
                      children: [
                        const ProfileOverview(),
                        sectionGap,
                        const AccuracyChart(),
                      ],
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
