import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../viewmodels/question_view_model.dart';

class AnswerOptionButton extends StatelessWidget {
  const AnswerOptionButton({
    super.key,
    required this.letter,
    required this.text,
    required this.state,
    required this.onTap,
  });

  final String letter;
  final String text;
  final AnswerState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color background = context.colors.surfaceContainerHigh;
    Color textColor = context.colors.onSurface;
    Color borderColor = background;
    Icon? icon;

    if (state == AnswerState.correct) {
      background = context.gameColors.correct;
      textColor = context.gameColors.onCorrect;
      borderColor = background;
      icon = Icon(Icons.check_circle_rounded, color: textColor);
    } else if (state == AnswerState.wrong) {
      background = context.gameColors.wrong;
      textColor = context.gameColors.onWrong;
      borderColor = background;
      icon = Icon(Icons.cancel_rounded, color: textColor);
    } else if (state == AnswerState.revealed) {
      borderColor = context.gameColors.correct;
      icon = Icon(Icons.check_circle_rounded, color: context.gameColors.correct);
    }

    double opacity = 1;
    if (state == AnswerState.removed) {
      opacity = 0.3;
    }

    VoidCallback? tapAction;
    if (state == AnswerState.normal) {
      tapAction = onTap;
    }

    return Opacity(
      opacity: opacity,
      child: Card(
        margin: EdgeInsets.zero,
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(context.spacing.radius),
          side: BorderSide(color: borderColor, width: 2),
        ),
        child: ListTile(
          leading: CircleAvatar(child: Text(letter)),
          title: Text(text),
          textColor: textColor,
          trailing: icon,
          onTap: tapAction,
        ),
      ),
    );
  }
}
