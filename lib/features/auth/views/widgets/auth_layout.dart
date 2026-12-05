import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_logo.dart';
import 'auth_brand_panel.dart';

/// The frame shared by Login, Register and Password recovery.
/// Each page gives only its form as [child].
///
/// Phone: pink background, logo on top, the form in a rounded card.
/// Wide:  pink brand panel on the left, the form card on the right.
class AuthLayout extends StatelessWidget {
  const AuthLayout({super.key, required this.child});

  final Widget child;

  /// The form card never gets wider than this on big screens.
  static const double _formMaxWidth = 420;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;

    final Widget formCard = Card(
      child: Padding(
        padding: EdgeInsets.all(spacing.lg),
        child: child,
      ),
    );

    return ResponsiveLayout(
      phone: Container(
        color: context.colors.primaryContainer,
        child: SafeArea(
          // ListView: the user can scroll when the keyboard is open.
          child: ListView(
            padding: EdgeInsets.all(spacing.md),
            children: [
              SizedBox(height: spacing.lg),
              const AppLogo(size: 88, showName: false),
              SizedBox(height: spacing.sm),
              // Own Text (not AppLogo's name): AppLogo writes the name in
              // pink, which is hard to read on the pink background.
              Text(
                AppStrings.appName,
                textAlign: TextAlign.center,
                style: context.textStyles.headlineMedium?.copyWith(
                  color: context.colors.onPrimaryContainer,
                ),
              ),
              SizedBox(height: spacing.lg),
              formCard,
            ],
          ),
        ),
      ),
      wide: Row(
        children: [
          const Expanded(child: AuthBrandPanel()),
          Expanded(
            child: SafeArea(
              child: Center(
                child: SizedBox(
                  width: _formMaxWidth,
                  child: ListView(
                    shrinkWrap: true,
                    padding: EdgeInsets.all(spacing.lg),
                    children: [formCard],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
