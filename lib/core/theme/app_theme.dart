import 'package:flutter/material.dart';

import 'app_spacing.dart';
import 'game_colors.dart';

/// Builds the app's light and dark Material 3 themes.
///
/// This is the ONLY place where colours, fonts and text styles are defined.
/// Widgets read them through `Theme.of(context)` (see the extension at the
/// bottom of this file), never by writing `Color(...)` or `TextStyle(...)`.
abstract final class AppTheme {
  /// Brand colours (decided in TEAM_PLAN.md).
  static const Color _hotPink = Color(0xFFE91E63);
  static const Color _teal = Color(0xFF00BFA5);

  /// Font families, declared in pubspec.yaml.
  static const String _headingFont = 'Fredoka';
  static const String _bodyFont = 'Nunito';

  // Built once and reused, so switching themes doesn't rebuild them.
  static final ThemeData light = _build(Brightness.light);
  static final ThemeData dark = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final bool isLight = brightness == Brightness.light;

    // Material 3 generates the whole palette (primary, surfaces, text colours
    // that are readable on top of them, ...) from one seed colour.
    // `fidelity` keeps the primary close to the real hot pink instead of a
    // washed-out version.
    final ColorScheme pink = ColorScheme.fromSeed(
      seedColor: _hotPink,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
    );

    // The generated "secondary" is just a muted pink, so teal goes into the
    // "tertiary" role, which Material 3 intends for contrasting accents.
    // We generate a teal palette and borrow its matching tones.
    final ColorScheme teal = ColorScheme.fromSeed(
      seedColor: _teal,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
    );

    final ColorScheme colorScheme = pink.copyWith(
      tertiary: teal.primary,
      onTertiary: teal.onPrimary,
      tertiaryContainer: teal.primaryContainer,
      onTertiaryContainer: teal.onPrimaryContainer,
    );

    // Start with Nunito everywhere, then switch the big styles to Fredoka.
    final ThemeData base = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: _bodyFont,
    );

    final TextTheme textTheme = base.textTheme.copyWith(
      // Display styles are used for big numbers (score, timer), so they get
      // tabular figures: every digit has the same width and the countdown
      // doesn't jiggle.
      displayLarge: _heading(base.textTheme.displayLarge, tabular: true),
      displayMedium: _heading(base.textTheme.displayMedium, tabular: true),
      displaySmall: _heading(base.textTheme.displaySmall, tabular: true),
      headlineLarge: _heading(base.textTheme.headlineLarge),
      headlineMedium: _heading(base.textTheme.headlineMedium),
      headlineSmall: _heading(base.textTheme.headlineSmall),
    );

    const AppSpacing spacing = AppSpacing.regular;

    return base.copyWith(
      textTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[
        spacing,
        GameColors(
          correct: isLight ? const Color(0xFF2E7D32) : const Color(0xFF81C784),
          onCorrect: isLight ? Colors.white : const Color(0xFF0B3D0E),
          wrong: colorScheme.error,
          onWrong: colorScheme.onError,
          timerWarning:
              isLight ? const Color(0xFFEF6C00) : const Color(0xFFFFB74D),
        ),
      ],
      // Shared shapes so every card, button and text field looks the same.
      cardTheme: CardThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(spacing.radius),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(spacing.radius),
          ),
        ),
      ),
      // Main action buttons (Lab 2's ElevatedButton): filled pink, so they
      // stand out on cards. Set once here, not on every button.
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(spacing.radius),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(spacing.radius),
        ),
      ),
    );
  }

  static TextStyle? _heading(TextStyle? style, {bool tabular = false}) {
    return style?.copyWith(
      fontFamily: _headingFont,
      fontWeight: FontWeight.w600,
      fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
    );
  }
}

/// Short-cuts so widgets can write `context.spacing.md` or
/// `context.gameColors.correct` instead of the long `Theme.of(...)` form.
extension ThemeContext on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get textStyles => Theme.of(this).textTheme;
  AppSpacing get spacing => Theme.of(this).extension<AppSpacing>()!;
  GameColors get gameColors => Theme.of(this).extension<GameColors>()!;
}
