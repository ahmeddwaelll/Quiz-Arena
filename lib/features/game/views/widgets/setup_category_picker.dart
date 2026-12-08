import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../models/game_config.dart';
import '../../viewmodels/game_setup_view_model.dart';
import 'setup_section.dart';

class SetupCategoryPicker extends StatelessWidget {
  const SetupCategoryPicker({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GameSetupViewModel>();

    if (vm.mode == GameMode.customPack) {
      return SetupSection(
        title: 'Pack',
        child: Card(
          child: ListTile(
            leading: const Icon(Icons.style_rounded),
            title: Text(GameSetupViewModel.packName),
            subtitle: const Text('Your custom question pack'),
          ),
        ),
      );
    }

    return SetupSection(
      title: 'Category',
      child: Wrap(
        spacing: context.spacing.sm,
        runSpacing: context.spacing.sm,
        children: [
          for (final category in GameSetupViewModel.categories)
            ChoiceChip(
              label: Text(category),
              selected: vm.category == category,
              onSelected: (_) => vm.setCategory(category),
            ),
        ],
      ),
    );
  }
}