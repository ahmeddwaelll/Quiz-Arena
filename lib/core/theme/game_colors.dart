import 'package:flutter/material.dart';

/// Extra colours the game needs that Material's ColorScheme doesn't have.
///
/// Each theme (light / dark) gets its own values, set in app_theme.dart.
/// Use `context.gameColors.correct` etc. in widgets.
@immutable
class GameColors extends ThemeExtension<GameColors> {
  const GameColors({
    required this.correct,
    required this.onCorrect,
    required this.wrong,
    required this.onWrong,
    required this.timerWarning,
  });

  /// Background of a correct answer.
  final Color correct;

  /// Text / icon colour on top of [correct].
  final Color onCorrect;

  /// Background of a wrong answer (same as the theme's error colour).
  final Color wrong;

  /// Text / icon colour on top of [wrong].
  final Color onWrong;

  /// Timer colour during the last seconds.
  final Color timerWarning;

  @override
  GameColors copyWith({
    Color? correct,
    Color? onCorrect,
    Color? wrong,
    Color? onWrong,
    Color? timerWarning,
  }) {
    return GameColors(
      correct: correct ?? this.correct,
      onCorrect: onCorrect ?? this.onCorrect,
      wrong: wrong ?? this.wrong,
      onWrong: onWrong ?? this.onWrong,
      timerWarning: timerWarning ?? this.timerWarning,
    );
  }

  @override
  GameColors lerp(GameColors? other, double t) {
    if (other == null) return this;
    return GameColors(
      correct: Color.lerp(correct, other.correct, t)!,
      onCorrect: Color.lerp(onCorrect, other.onCorrect, t)!,
      wrong: Color.lerp(wrong, other.wrong, t)!,
      onWrong: Color.lerp(onWrong, other.onWrong, t)!,
      timerWarning: Color.lerp(timerWarning, other.timerWarning, t)!,
    );
  }
}
