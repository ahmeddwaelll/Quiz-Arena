import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class QuestionLifelines extends StatelessWidget {
  const QuestionLifelines({
    super.key,
    required this.canUseFiftyFifty,
    required this.canSkip,
    required this.onFiftyFifty,
    required this.onSkip,
  });

  final bool canUseFiftyFifty;
  final bool canSkip;
  final VoidCallback onFiftyFifty;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: FilledButton.tonalIcon(
            onPressed: canUseFiftyFifty ? onFiftyFifty : null,
            icon: const Icon(Icons.filter_2_rounded),
            label: const Text('50/50'),
          ),
        ),
        SizedBox(width: context.spacing.md),
        Expanded(
          child: FilledButton.tonalIcon(
            onPressed: canSkip ? onSkip : null,
            icon: const Icon(Icons.skip_next_rounded),
            label: const Text('Skip'),
          ),
        ),
      ],
    );
  }
}
