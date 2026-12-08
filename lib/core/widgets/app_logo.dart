import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import '../theme/app_theme.dart';

/// The app logo. Temporary: a built-in icon in a hot-pink circle.
///
/// Use this widget everywhere the logo appears, so a real logo can later
/// replace it here, in one place.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 96, this.showName = true});

  /// Diameter of the circle.
  final double size;

  /// Whether to show the app name under the circle.
  final bool showName;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: context.colors.primary,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.quiz_rounded,
            size: size * 0.55,
            color: context.colors.onPrimary,
          ),
        ),
        if (showName) ...[
          SizedBox(height: context.spacing.sm),
          Text(
            AppStrings.appName,
            style: context.textStyles.headlineMedium?.copyWith(
              color: context.colors.primary,
            ),
          ),
        ],
      ],
    );
  }
}
