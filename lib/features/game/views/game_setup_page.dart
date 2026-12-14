import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/responsive/responsive_layout.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/repositories/auth_repository.dart';
import '../../auth/repositories/player_repository.dart';
import '../models/game_config.dart';
import '../repositories/category_repository.dart';
import '../viewmodels/game_setup_view_model.dart';
import 'widgets/setup_category_picker.dart';
import 'widgets/setup_difficulty_selector.dart';
import 'widgets/setup_mode_selector.dart';
import 'widgets/setup_opponent.dart';
import 'widgets/setup_players.dart';
import 'widgets/setup_question_count.dart';
import 'widgets/setup_summary.dart';

class GameSetupPage extends StatelessWidget {
  const GameSetupPage({super.key, this.initialMode = GameMode.solo});

  final GameMode initialMode;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => GameSetupViewModel(
        initialMode,
        categoryRepository: context.read<CategoryRepository>(),
        playerRepository: context.read<PlayerRepository>(),
        auth: context.read<AuthRepository>(),
      ),
      child: const _SetupView(),
    );
  }
}

String _title(GameMode mode) => switch (mode) {
  GameMode.solo => 'Solo Game',
  GameMode.passAndPlay => 'Pass & Play',
  GameMode.challenge => 'Challenge a Friend',
  GameMode.customPack => 'Custom Pack',
};

List<Widget> _withGaps(List<Widget> items, double gap) {
  return [
    for (var i = 0; i < items.length; i++) ...[
      if (i > 0) SizedBox(height: gap),
      items[i],
    ],
  ];
}

const List<Widget> _mainSections = [
  SetupModeSelector(),
  SetupCategoryPicker(),
  SetupDifficultySelector(),
  SetupQuestionCount(),
];

Widget? _modeSection(GameMode mode) => switch (mode) {
  GameMode.passAndPlay => const SetupPlayers(),
  GameMode.challenge => const SetupOpponent(),
  _ => null,
};

class _SetupView extends StatelessWidget {
  const _SetupView();

  @override
  Widget build(BuildContext context) {
    final mode = context.select<GameSetupViewModel, GameMode>((vm) => vm.mode);
    return Scaffold(
      appBar: AppBar(title: Text(_title(mode))),
      body: const ResponsiveLayout(phone: _PhoneBody(), wide: _WideBody()),
    );
  }
}

class _PhoneBody extends StatelessWidget {
  const _PhoneBody();

  @override
  Widget build(BuildContext context) {
    final mode = context.select<GameSetupViewModel, GameMode>((vm) => vm.mode);
    final extra = _modeSection(mode);
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(context.spacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: _withGaps([
                ..._mainSections,
                ?extra,
              ], context.spacing.lg),
            ),
          ),
        ),
        Material(
          color: context.colors.surfaceContainer,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.all(context.spacing.md),
              child: const SetupSummary(),
            ),
          ),
        ),
      ],
    );
  }
}

class _WideBody extends StatelessWidget {
  const _WideBody();

  @override
  Widget build(BuildContext context) {
    final mode = context.select<GameSetupViewModel, GameMode>((vm) => vm.mode);
    final extra = _modeSection(mode);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(context.spacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: _withGaps(_mainSections, context.spacing.lg),
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(context.spacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: _withGaps([
                ?extra,
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(context.spacing.md),
                    child: const SetupSummary(),
                  ),
                ),
              ], context.spacing.lg),
            ),
          ),
        ),
      ],
    );
  }
}