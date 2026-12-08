import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_logo.dart';

/// The pink panel on the left of the auth pages on wide screens:
/// logo, tagline and three short features.
class AuthBrandPanel extends StatelessWidget {
  const AuthBrandPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;

    return Container(
      color: context.colors.primaryContainer,
      // Center + shrinkWrap: centred when it fits, scrolls when the screen
      // is short (a phone in landscape).
      child: Center(
        child: ListView(
          shrinkWrap: true,
          padding: EdgeInsets.all(spacing.lg),
          children: [
            const AppLogo(size: 120, showName: false),
            SizedBox(height: spacing.sm),
            // Own Text: AppLogo's pink name is hard to read on pink.
            Text(
              AppStrings.appName,
              textAlign: TextAlign.center,
              style: context.textStyles.headlineMedium?.copyWith(
                color: context.colors.onPrimaryContainer,
              ),
            ),
            SizedBox(height: spacing.xs),
            Text(
              AppStrings.tagline,
              textAlign: TextAlign.center,
              style: context.textStyles.titleMedium?.copyWith(
                color: context.colors.onPrimaryContainer,
              ),
            ),
            SizedBox(height: spacing.lg),
            // The three lines as one block, left-aligned, in the middle.
            Center(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  _Feature(Icons.timer_rounded, 'Timed rounds'),
                  _Feature(Icons.sports_kabaddi_rounded, 'Challenge friends'),
                  _Feature(Icons.leaderboard_rounded, 'Climb the leaderboard'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One feature line: a teal icon and a short text.
class _Feature extends StatelessWidget {
  const _Feature(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: context.spacing.xs),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: context.colors.tertiary),
          SizedBox(width: context.spacing.sm),
          Text(
            text,
            style: context.textStyles.bodyLarge?.copyWith(
              color: context.colors.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}
