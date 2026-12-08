import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../viewmodels/game_setup_view_model.dart';

class SetupSummary extends StatelessWidget {
  const SetupSummary({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GameSetupViewModel>();
    final hint = vm.startHint;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          vm.summary,
          style: context.textStyles.titleSmall,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: context.spacing.sm),
        FilledButton.icon(
          onPressed: vm.canStart
              ? () => context.push(AppRoutes.question, extra: vm.buildConfig())
              : null,
          icon: const Icon(Icons.play_arrow_rounded),
          label: const Text('Start game'),
        ),
        if (hint != null)
          Padding(
            padding: EdgeInsets.only(top: context.spacing.sm),
            child: Text(
              hint,
              textAlign: TextAlign.center,
              style: context.textStyles.bodySmall?.copyWith(
                color: context.colors.error,
              ),
            ),
          ),
      ],
    );
  }
}