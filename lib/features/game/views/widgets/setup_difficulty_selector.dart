import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/game_setup_view_model.dart';
import 'setup_section.dart';

class SetupDifficultySelector extends StatelessWidget {
  const SetupDifficultySelector({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GameSetupViewModel>();
    return SetupSection(
      title: 'Difficulty',
      child: SizedBox(
        width: double.infinity,
        child: SegmentedButton<String>(
          showSelectedIcon: false,
          segments: [
            for (final value in GameSetupViewModel.difficulties)
              ButtonSegment(
                value: value,
                label: Text(GameSetupViewModel.difficultyLabel(value)),
              ),
          ],
          selected: {vm.difficulty},
          onSelectionChanged: (selection) => vm.setDifficulty(selection.first),
        ),
      ),
    );
  }
}