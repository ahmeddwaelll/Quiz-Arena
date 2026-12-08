import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/game_config.dart';
import '../../viewmodels/game_setup_view_model.dart';
import 'setup_section.dart';

class SetupModeSelector extends StatelessWidget {
  const SetupModeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GameSetupViewModel>();
    return SetupSection(
      title: 'Mode',
      child: SizedBox(
        width: double.infinity,
        child: SegmentedButton<GameMode>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: GameMode.solo, label: Text('Solo')),
            ButtonSegment(
              value: GameMode.passAndPlay,
              label: Text('Pass & Play'),
            ),
            ButtonSegment(value: GameMode.challenge, label: Text('Challenge')),
          ],
          selected: {vm.mode},
          onSelectionChanged: (selection) => vm.setMode(selection.first),
        ),
      ),
    );
  }
}