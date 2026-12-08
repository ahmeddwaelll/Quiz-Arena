import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class DailyChallengeCard extends StatelessWidget {
  const DailyChallengeCard({
    super.key,
    required this.category,
    required this.difficulty,
    required this.questionCount,
    required this.timeLeft,
    required this.completed,
    required this.score,
    required this.onPlay,
  });

  final String category;
  final String difficulty;
  final int questionCount;
  final String timeLeft;
  final bool completed;
  final int score;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final onCard = context.colors.onPrimaryContainer;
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
                Text(
                  'Daily Challenge',
                  style: context.textStyles.titleLarge?.copyWith(
                    color: onCard,
                  ),
                ),
              ],
            ),
            SizedBox(height: context.spacing.sm),
            Wrap(
              spacing: context.spacing.sm,
              runSpacing: context.spacing.xs,
              children: [
                Chip(label: Text(category)),
                Chip(label: Text('$questionCount questions · $difficulty')),
              ],
            ),
            SizedBox(height: context.spacing.sm),
            Text(
              'Ends in $timeLeft',
              style: context.textStyles.bodyMedium?.copyWith(color: onCard),
            ),
            SizedBox(height: context.spacing.md),
            if (completed)
              Row(
                children: [
                  Icon(Icons.check_circle_rounded, color: onCard),
                  SizedBox(width: context.spacing.sm),
                  Text(
                    'Completed · Score $score',
                    style: context.textStyles.titleMedium?.copyWith(
                      color: onCard,
                    ),
                  ),
                ],
              )
            else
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