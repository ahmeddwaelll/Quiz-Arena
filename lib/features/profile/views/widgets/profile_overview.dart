import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../viewmodels/profile_view_model.dart';

class ProfileOverview extends StatelessWidget {
  const ProfileOverview({super.key, this.sideBySide = false});

  final bool sideBySide;

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileViewModel>();
    final header = _ProfileHeader(profile: profile);
    final stats = _ProfileStats(profile: profile);
    if (sideBySide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: header),
          SizedBox(width: context.spacing.md),
          Expanded(child: stats),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        SizedBox(height: context.spacing.md),
        stats,
      ],
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.profile});

  final ProfileViewModel profile;

  @override
  Widget build(BuildContext context) {
    final memberSince = MaterialLocalizations.of(
      context,
    ).formatMonthYear(profile.memberSince);
    final initials = profile.nickname
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .take(2)
        .map((word) => word.characters.first.toUpperCase())
        .join();

    return Card(
      child: Padding(
        padding: EdgeInsets.all(context.spacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: context.spacing.lg,
              child: Text(initials, style: context.textStyles.titleMedium),
            ),
            SizedBox(width: context.spacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile.nickname,
                    style: context.textStyles.headlineSmall,
                  ),
                  Text(
                    'Member since $memberSince',
                    style: context.textStyles.bodyMedium,
                  ),
                  SizedBox(height: context.spacing.sm),
                  Chip(label: Text('Global #${profile.globalRank}')),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Edit profile',
              icon: const Icon(Icons.edit_rounded),
              onPressed: () => ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Coming soon'))),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileStats extends StatelessWidget {
  const _ProfileStats({required this.profile});

  final ProfileViewModel profile;

  @override
  Widget build(BuildContext context) {
    final labels = MaterialLocalizations.of(context);
    final stats = [
      (
        icon: Icons.sports_esports_rounded,
        label: 'Games played',
        value: labels.formatDecimal(profile.gamesPlayed),
      ),
      (
        icon: Icons.track_changes_rounded,
        label: 'Accuracy',
        value: '${profile.accuracyPercent}%',
      ),
      (
        icon: Icons.local_fire_department_rounded,
        label: 'Best streak',
        value: labels.formatDecimal(profile.bestStreak),
      ),
      (
        icon: Icons.emoji_events_rounded,
        label: 'Best score',
        value: labels.formatDecimal(profile.bestScore),
      ),
    ];

    return Column(
      children: [
        for (var index = 0; index < stats.length; index += 2)
          Row(
            children: [
              for (final stat in stats.skip(index).take(2))
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: EdgeInsets.all(context.spacing.sm),
                      child: Column(
                        children: [
                          Icon(stat.icon, color: context.colors.tertiary),
                          SizedBox(height: context.spacing.xs),
                          Text(
                            stat.value,
                            style: context.textStyles.titleLarge?.copyWith(
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          Text(
                            stat.label,
                            style: context.textStyles.labelMedium,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
