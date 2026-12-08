import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/game_setup_view_model.dart';
import 'setup_section.dart';

class SetupOpponent extends StatelessWidget {
  const SetupOpponent({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GameSetupViewModel>();
    return SetupSection(
      title: 'Opponent',
      child: DropdownMenu<String>(
        expandedInsets: EdgeInsets.zero,
        label: const Text('Choose a friend'),
        initialSelection: vm.opponent,
        dropdownMenuEntries: [
          for (final friend in GameSetupViewModel.friends)
            DropdownMenuEntry(value: friend, label: friend),
        ],
        onSelected: vm.setOpponent,
      ),
    );
  }
}