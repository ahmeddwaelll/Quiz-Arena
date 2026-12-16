import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class DailyChallengeCard extends StatelessWidget {
  const DailyChallengeCard({
    super.key,
    required this.category,
    required this.difficulty,
    required this.questionCount,
    required this.timeLeft,
    required this.score,
    required this.onPlay,
  });

  final String? category;
  final String difficulty;
  final int questionCount;
  final String timeLeft;
  final int? score;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final onCard = context.colors.onPrimaryContainer;
    final name = category;
    final done = score;
    return Card(
      color: context.colors.primaryContainer,
      child: Padding(
        padding: EdgeInsets.all(context.spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.bolt_rounded, color: onCard),
                SizedBox(width: context.spacing.sm),
                Expanded(
                  child: Text(
                    'Daily Challenge',
                    style: context.textStyles.titleLarge?.copyWith(
                      color: onCard,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: context.spacing.sm),
            if (name != null)
              Wrap(
                spacing: context.spacing.sm,
                runSpacing: context.spacing.xs,
                children: [
                  Chip(label: Text(name)),
                  Chip(label: Text('$questionCount questions · $difficulty')),
                ],
              )
            else if (done == null)
              Text(
                "Connect to the internet to load today's challenge",
                style: context.textStyles.bodyMedium?.copyWith(color: onCard),
              ),
            SizedBox(height: context.spacing.sm),
            Text(
              'Ends in $timeLeft',
              style: context.textStyles.bodyMedium?.copyWith(color: onCard),
            ),
            SizedBox(height: context.spacing.md),
            if (done != null)
              Row(
                children: [
                  Icon(Icons.check_circle_rounded, color: onCard),
                  SizedBox(width: context.spacing.sm),
                  Expanded(
                    child: Text(
                      'Completed · Score $done',
                      style: context.textStyles.titleMedium?.copyWith(
                        color: onCard,
                      ),
                    ),
                  ),
                ],
              )
            else if (name != null)
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: onPlay,
                  child: const Text('Play'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}