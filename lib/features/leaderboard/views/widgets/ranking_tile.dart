import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../models/leaderboard_entry.dart';

class RankingTile extends StatelessWidget {
  const RankingTile({super.key, required this.entry});

  final LeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    final foreground = entry.isCurrentUser
        ? context.colors.onPrimaryContainer
        : context.colors.onSurface;
    return ListTile(
      selected: entry.isCurrentUser,
      selectedTileColor: context.colors.primaryContainer,
      selectedColor: foreground,
      textColor: foreground,
      leading: Text('#${entry.rank}', style: context.textStyles.titleSmall),
      title: Row(
        children: [
          CircleAvatar(child: Text(entry.initials)),
          SizedBox(width: context.spacing.sm),
          Expanded(
            child: Text(entry.nickname, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
      subtitle: Text('${entry.gamesPlayed} games played'),
      trailing: Text(
        '${entry.score}',
        style: context.textStyles.titleMedium?.copyWith(
          color: foreground,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
