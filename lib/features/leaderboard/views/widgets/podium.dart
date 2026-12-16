import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../models/leaderboard_entry.dart';

class Podium extends StatelessWidget {
  const Podium({super.key, required this.entries});

  final List<LeaderboardEntry> entries;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final index in [1, 0, 2].where((i) => i < entries.length))
          Expanded(child: _PodiumPlace(entry: entries[index])),
      ],
    );
  }
}

class _PodiumPlace extends StatelessWidget {
  const _PodiumPlace({required this.entry});

  final LeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    final first = entry.rank == 1;
    return Card(
      shape: entry.isCurrentUser
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: context.colors.primary, width: 2),
            )
          : null,
      color: first ? context.colors.tertiaryContainer : null,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          context.spacing.xs,
          first ? context.spacing.xl : context.spacing.sm,
          context.spacing.xs,
          context.spacing.sm,
        ),
        child: Column(
          children: [
            Icon(
              Icons.emoji_events_rounded,
              color: first ? context.colors.onTertiaryContainer : null,
              semanticLabel: 'Rank ${entry.rank}',
            ),
            SizedBox(height: context.spacing.xs),
            CircleAvatar(child: Text(entry.initials)),
            SizedBox(height: context.spacing.xs),
            Text(
              entry.nickname,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textStyles.labelLarge,
            ),
            Text(
              '${entry.score}',
              style: context.textStyles.titleMedium?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
