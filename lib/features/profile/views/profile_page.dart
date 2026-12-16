import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/responsive/responsive_layout.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/sync/connectivity_service.dart';
import '../../challenges/repositories/challenge_repository.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/empty_state.dart';
import '../../auth/repositories/auth_repository.dart';
import '../../leaderboard/repositories/leaderboard_repository.dart';
import '../repositories/profile_repository.dart';
import '../viewmodels/profile_view_model.dart';
import 'widgets/accuracy_chart.dart';
import 'widgets/challenges_section.dart';
import 'widgets/match_history_section.dart';
import 'widgets/profile_overview.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<AuthRepository>().currentPlayer;
    if (player == null) {
      return const Scaffold(
        body: EmptyState(
          icon: Icons.person_outline,
          title: 'No active player',
          message: 'Sign in to see your profile.',
        ),
      );
    }
    return ChangeNotifierProvider(
      key: ValueKey(player.id),
      create: (context) => ProfileViewModel(
        player,
        context.read<ProfileRepository>(),
        context.read<LeaderboardRepository>(),
        context.read<ChallengeRepository>(),
        context.read<ConnectivityService>(),
      )..refresh(),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileViewModel>();
    final spacing = context.spacing;
    final sectionGap = SizedBox(height: spacing.lg);

    return Scaffold(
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
      body: profile.loading
          ? const Center(child: CircularProgressIndicator())
          : profile.failed
          ? EmptyState(
              icon: Icons.error_outline,
              title: 'Profile unavailable',
              message: 'Could not load saved matches.',
              actionLabel: 'Retry',
              onAction: profile.refresh,
            )
          : RefreshIndicator(
              onRefresh: profile.refresh,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: spacing.md),
                  child: ResponsiveLayout(
                    phone: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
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
                            physics: const AlwaysScrollableScrollPhysics(),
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
                            physics: const AlwaysScrollableScrollPhysics(),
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
