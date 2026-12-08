import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class QuestionFeedback extends StatelessWidget {
  const QuestionFeedback({
    super.key,
    required this.isTimeUp,
    required this.answeredCorrectly,
    required this.points,
    required this.isLastQuestion,
    required this.onNext,
  });

  final bool isTimeUp;
  final bool answeredCorrectly;
  final int points;
  final bool isLastQuestion;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    String message = 'Wrong';
    Color color = context.gameColors.wrong;

    if (isTimeUp) {
      message = "Time's up!";
      color = context.gameColors.timerWarning;
    } else if (answeredCorrectly) {
      message = 'Correct! +$points';
      color = context.gameColors.correct;
    }

    String buttonText = 'Next';
    if (isLastQuestion) {
      buttonText = 'See results';
    }

    return Column(
      children: [
        Text(
          message,
          style: context.textStyles.titleMedium?.copyWith(color: color),
        ),
        SizedBox(height: context.spacing.sm),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: onNext,
            child: Text(buttonText),
          ),
        ),
      ],
    );
  }
}
