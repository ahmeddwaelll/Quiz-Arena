import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class StreakCard extends StatelessWidget {
  const StreakCard({super.key, required this.days, required this.weekPlayed});

  final int days;
  final List<bool> weekPlayed;

  static const _weekLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final onCard = context.colors.onTertiaryContainer;
    return Card(
      color: context.colors.tertiaryContainer,
      child: Padding(
        padding: EdgeInsets.all(context.spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(
                  Icons.local_fire_department_rounded,
                  color: context.colors.tertiary,
                  size: context.spacing.xl,
                ),
                SizedBox(width: context.spacing.sm),
                Text(
                  '$days',
                  style: context.textStyles.displaySmall?.copyWith(
                    color: onCard,
                  ),
                ),
                SizedBox(width: context.spacing.sm),
                Text(
                  'day streak',
                  style: context.textStyles.titleMedium?.copyWith(
                    color: onCard,
                  ),
                ),
              ],
            ),
            SizedBox(height: context.spacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 0; i < weekPlayed.length; i++)
                  _DayDot(label: _weekLabels[i], played: weekPlayed[i]),
              ],
            ),
            SizedBox(height: context.spacing.md),
            Text(
              'Play today to keep it going!',
              style: context.textStyles.bodySmall?.copyWith(color: onCard),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({required this.label, required this.played});

  final String label;
  final bool played;

  @override
  Widget build(BuildContext context) {
    final onCard = context.colors.onTertiaryContainer;
    return Column(
      children: [
        Text(
          label,
          style: context.textStyles.labelSmall?.copyWith(color: onCard),
        ),
        SizedBox(height: context.spacing.xs),
        Container(
          width: context.spacing.lg,
          height: context.spacing.lg,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: played
                ? context.colors.tertiary
                : onCard.withValues(alpha: 0.15),
          ),
          child: played
              ? Icon(
            Icons.check_rounded,
            size: context.spacing.md,
            color: context.colors.onTertiary,
          )
              : null,
        ),
      ],
    );
  }
}