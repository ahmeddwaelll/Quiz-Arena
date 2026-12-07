import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../models/game_result.dart';

class ResultsReviewCard extends StatelessWidget {
  const ResultsReviewCard({
    super.key,
    required this.number,
    required this.answer,
  });

  final int number;
  final AnswerRecord answer;

  @override
  Widget build(BuildContext context) {
    final question = answer.question;
    final chosen = answer.chosenIndex;
    final player = answer.playerName;

    String yourAnswer = "Time's up";
    IconData icon = Icons.timer_off_rounded;
    Color color = context.gameColors.timerWarning;

    if (answer.skipped) {
      yourAnswer = 'Skipped';
      icon = Icons.skip_next_rounded;
      color = context.colors.onSurfaceVariant;
    } else if (chosen != null) {
      yourAnswer = question.options[chosen];
      if (answer.isCorrect) {
        icon = Icons.check_circle_rounded;
        color = context.gameColors.correct;
      } else {
        icon = Icons.cancel_rounded;
        color = context.gameColors.wrong;
      }
    }

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(context.spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Q$number · ${question.category}',
                    style: context.textStyles.labelLarge,
                  ),
                ),
                const Icon(Icons.timer_rounded),
                Text('${answer.timeTaken.inSeconds} s'),
              ],
            ),
            if (player != null)
              Text(
                player,
                style: context.textStyles.labelMedium?.copyWith(color: context.colors.primary),
              ),
            SizedBox(height: context.spacing.sm),
            Text(question.text, style: context.textStyles.titleMedium),
            SizedBox(height: context.spacing.sm),
            Row(
              children: [
                Icon(icon, color: color),
                SizedBox(width: context.spacing.sm),
                Expanded(
                  child: Text(
                    yourAnswer,
                    style: context.textStyles.bodyLarge?.copyWith(color: color),
                  ),
                ),
              ],
            ),
            if (!answer.isCorrect)
              Text(
                'Correct answer: ${question.options[question.correctIndex]}',
                style: context.textStyles.bodyMedium?.copyWith(color: context.gameColors.correct),
              ),
          ],
        ),
      ),
    );
  }
}
