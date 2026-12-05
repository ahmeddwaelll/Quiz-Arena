import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// Spacing and corner radius values, stored inside the theme.
///
/// Use `context.spacing.md` instead of typing numbers like `16` in widgets,
/// so the whole app keeps the same rhythm.
@immutable
class AppSpacing extends ThemeExtension<AppSpacing> {
  const AppSpacing({
    required this.xs,
    required this.sm,
    required this.md,
    required this.lg,
    required this.xl,
    required this.radius,
  });

  final double xs; // 4  – tiny gaps (icon to text)
  final double sm; // 8  – between related items
  final double md; // 16 – default padding
  final double lg; // 24 – between sections
  final double xl; // 32 – big empty areas
  final double radius; // corner radius of cards, buttons, fields

  static const AppSpacing regular = AppSpacing(
    xs: 4,
    sm: 8,
    md: 16,
    lg: 24,
    xl: 32,
    radius: 16,
  );

  // copyWith and lerp are required by ThemeExtension.
  @override
  AppSpacing copyWith({
    double? xs,
    double? sm,
    double? md,
    double? lg,
    double? xl,
    double? radius,
  }) {
    return AppSpacing(
      xs: xs ?? this.xs,
      sm: sm ?? this.sm,
      md: md ?? this.md,
      lg: lg ?? this.lg,
      xl: xl ?? this.xl,
      radius: radius ?? this.radius,
    );
  }

  /// Used when animating between two themes.
  @override
  AppSpacing lerp(AppSpacing? other, double t) {
    if (other == null) return this;
    return AppSpacing(
      xs: lerpDouble(xs, other.xs, t)!,
      sm: lerpDouble(sm, other.sm, t)!,
      md: lerpDouble(md, other.md, t)!,
      lg: lerpDouble(lg, other.lg, t)!,
      xl: lerpDouble(xl, other.xl, t)!,
      radius: lerpDouble(radius, other.radius, t)!,
    );
  }
}
