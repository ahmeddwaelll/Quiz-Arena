import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class SetupSection extends StatelessWidget {
  const SetupSection({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: context.textStyles.titleMedium),
        SizedBox(height: context.spacing.sm),
        child,
      ],
    );
  }
}