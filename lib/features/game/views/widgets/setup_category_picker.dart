import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../viewmodels/game_setup_view_model.dart';
import 'setup_section.dart';

class SetupCategoryPicker extends StatelessWidget {
  const SetupCategoryPicker({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GameSetupViewModel>();
    final error = vm.categoriesError;
    return SetupSection(
      title: 'Category',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: context.spacing.sm,
            runSpacing: context.spacing.sm,
            children: [
              ChoiceChip(
                label: const Text(GameSetupViewModel.anyCategory),
                selected: vm.categoryId == null,
                onSelected: (_) =>
                    vm.setCategory(null, GameSetupViewModel.anyCategory),
              ),
              for (final category in vm.categories)
                ChoiceChip(
                  label: Text(category.name),
                  selected: vm.categoryId == category.id,
                  onSelected: (_) => vm.setCategory(category.id, category.name),
                ),
            ],
          ),
          if (vm.categoriesLoading)
            Padding(
              padding: EdgeInsets.only(top: context.spacing.sm),
              child: const LinearProgressIndicator(),
            ),
          if (error != null)
            Padding(
              padding: EdgeInsets.only(top: context.spacing.sm),
              child: Row(
                children: [
                  Icon(Icons.cloud_off_rounded, color: context.colors.error),
                  SizedBox(width: context.spacing.sm),
                  Expanded(
                    child: Text(
                      error,
                      style: context.textStyles.bodySmall?.copyWith(
                        color: context.colors.error,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: vm.retryCategories,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}