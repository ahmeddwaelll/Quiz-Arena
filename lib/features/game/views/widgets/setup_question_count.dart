import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../viewmodels/game_setup_view_model.dart';
import 'setup_section.dart';

class SetupQuestionCount extends StatelessWidget {
  const SetupQuestionCount({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GameSetupViewModel>();
    return SetupSection(
      title: 'Number of questions',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '${vm.questionCount}',
                style: context.textStyles.displaySmall?.copyWith(
                  color: context.colors.primary,
                ),
              ),
              SizedBox(width: context.spacing.sm),
              Text('questions', style: context.textStyles.titleMedium),
            ],
          ),
          Slider(
            value: vm.questionCount.toDouble(),
            min: GameSetupViewModel.minQuestions.toDouble(),
            max: GameSetupViewModel.maxQuestions.toDouble(),
            divisions:
            GameSetupViewModel.maxQuestions -
                GameSetupViewModel.minQuestions,
            label: '${vm.questionCount}',
            onChanged: (value) => vm.setQuestionCount(value.round()),
          ),
          Wrap(
            spacing: context.spacing.sm,
            children: [
              for (final count in GameSetupViewModel.quickCounts)
                ChoiceChip(
                  label: Text('$count'),
                  selected: vm.questionCount == count,
                  onSelected: (_) => vm.setQuestionCount(count),
                ),
            ],
          ),
        ],
      ),
    );
  }
}