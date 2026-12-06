import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class QuestionTimer extends StatelessWidget {
  const QuestionTimer({
    super.key,
    required this.remainingSeconds,
    required this.totalSeconds,
  });

  final int remainingSeconds;
  final int totalSeconds;

  @override
  Widget build(BuildContext context) {
    Color color = context.colors.primary;
    if (remainingSeconds <= 5) {
      color = context.gameColors.timerWarning;
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 96,
          height: 96,
          child: CircularProgressIndicator(
            value: remainingSeconds / totalSeconds,
            strokeWidth: 8,
            color: color,
          ),
        ),
        Text(
          '$remainingSeconds',
          style: context.textStyles.displaySmall,
        ),
      ],
    );
  }
}
