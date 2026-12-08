import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// The main button of Login, Register and Password recovery.
/// Shows [label], or a small spinner while [isLoading] is true.
class AuthSubmitButton extends StatelessWidget {
  const AuthSubmitButton({
    super.key,
    required this.label,
    required this.isLoading,
    required this.onPressed,
  });

  final String label;
  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      // null = disabled while loading, so it can't be tapped twice.
      onPressed: isLoading ? null : onPressed,
      // Swaps the text and the spinner with a short fade.
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: isLoading
            ? SizedBox.square(
                key: const ValueKey('loading'),
                dimension: context.spacing.lg,
                child: const CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(label, key: const ValueKey('text')),
      ),
    );
  }
}
