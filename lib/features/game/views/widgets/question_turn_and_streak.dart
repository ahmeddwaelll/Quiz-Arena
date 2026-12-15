import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class QuestionTurnAndStreak extends StatelessWidget {
  const QuestionTurnAndStreak({
    super.key,
    required this.playerName,
    required this.streak,
  });

  final String? playerName; // null in solo games: no "turn" chip
  final int streak;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (playerName != null) Chip(label: Text("$playerName's turn")),
        const Spacer(),
        if (streak >= 2) Icon(Icons.local_fire_department_rounded, color: context.colors.tertiary),
        if (streak >= 2) Text('×$streak'),
      ],
    );
  }
}
