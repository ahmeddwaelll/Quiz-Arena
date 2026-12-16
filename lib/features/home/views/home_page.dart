import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/responsive/responsive_layout.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/voice_command_button.dart';
import '../../auth/repositories/auth_repository.dart';
import '../../game/models/game_config.dart';
import '../../game/repositories/category_repository.dart';
import '../repositories/home_repository.dart';
import '../viewmodels/home_view_model.dart';
import 'widgets/daily_challenge_card.dart';
import 'widgets/game_mode_card.dart';
import 'widgets/streak_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => HomeViewModel(
        homeRepository: context.read<HomeRepository>(),
        categoryRepository: context.read<CategoryRepository>(),
        auth: context.read<AuthRepository>(),
      ),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Hi, ${vm.playerName} 👋',
          style: context.textStyles.titleLarge,
        ),
        actions: [
          const VoiceCommandButton(),
          Padding(
            padding: EdgeInsets.only(right: context.spacing.md),
            child: CircleAvatar(
              backgroundColor: context.colors.primaryContainer,
              foregroundColor: context.colors.onPrimaryContainer,
              child: Text(vm.initials),
            ),
          ),
        ],
      ),
      body: _body(context, vm),
    );
  }
}

Widget _body(BuildContext context, HomeViewModel vm) {
  if (vm.loading) {
    return const Center(child: CircularProgressIndicator());
  }
  if (vm.error != null) {
    return EmptyState(
      icon: Icons.cloud_off_rounded,
      title: 'Something went wrong',
      message: vm.error!,
      actionLabel: 'Retry',
      onAction: vm.retry,
    );
  }
  return RefreshIndicator(
    onRefresh: vm.refresh,
    child: ResponsiveLayout(
      phone: _PhoneBody(vm: vm),
      wide: _WideBody(vm: vm),
    ),
  );
}

class _PhoneBody extends StatelessWidget {
  const _PhoneBody({required this.vm});

  final HomeViewModel vm;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.all(context.spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StreakCard(days: vm.streakDays, weekPlayed: vm.weekPlayed),
          SizedBox(height: context.spacing.md),
          _dailyCard(context, vm),
          SizedBox(height: context.spacing.lg),
          Text('Game modes', style: context.textStyles.titleLarge),
          SizedBox(height: context.spacing.md),
          _modeGrid(context, _modeCards(context)),
        ],
      ),
    );
  }
}

class _WideBody extends StatelessWidget {
  const _WideBody({required this.vm});

  final HomeViewModel vm;

  @override
  Widget build(BuildContext context) {
    final cards = _modeCards(context);
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.all(context.spacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: StreakCard(
                    days: vm.streakDays,
                    weekPlayed: vm.weekPlayed,
                  ),
                ),
                SizedBox(width: context.spacing.lg),
                Expanded(child: _dailyCard(context, vm)),
              ],
            ),
          ),
          SizedBox(height: context.spacing.xl),
          Text('Game modes', style: context.textStyles.titleLarge),
          SizedBox(height: context.spacing.md),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < cards.length; i++) ...[
                  if (i > 0) SizedBox(width: context.spacing.md),
                  Expanded(child: cards[i]),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Widget _dailyCard(BuildContext context, HomeViewModel vm) {
  return DailyChallengeCard(
    category: vm.dailyCategory?.name,
    difficulty: vm.dailyDifficultyLabel,
    questionCount: vm.dailyQuestionCount,
    timeLeft: vm.timeLeft,
    score: vm.dailyScore,
    onPlay: () => _playDaily(context, vm),
  );
}

Future<void> _playDaily(BuildContext context, HomeViewModel vm) async {
  final config = vm.dailyConfig;
  if (config == null) return;
  await context.push(AppRoutes.question, extra: config);
  vm.refresh();
}

Widget _modeGrid(BuildContext context, List<Widget> cards) {
  Widget row(Widget left, Widget right) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: left),
        SizedBox(width: context.spacing.md),
        Expanded(child: right),
      ],
    ),
  );
  return Column(
    children: [
      row(cards[0], cards[1]),
      SizedBox(height: context.spacing.md),
      row(cards[2], cards[3]),
    ],
  );
}

List<Widget> _modeCards(BuildContext context) {
  return [
    GameModeCard(
      icon: Icons.person_rounded,
      title: 'Solo',
      subtitle: 'Beat your best score',
      onTap: () => context.push(AppRoutes.gameSetup, extra: GameMode.solo),
    ),
    GameModeCard(
      icon: Icons.groups_rounded,
      title: 'Pass & Play',
      subtitle: '2–4 players, one phone',
      onTap: () =>
          context.push(AppRoutes.gameSetup, extra: GameMode.passAndPlay),
    ),
    GameModeCard(
      icon: Icons.sports_kabaddi_rounded,
      title: 'Challenge a Friend',
      subtitle: 'Same questions, who wins?',
      onTap: () =>
          context.push(AppRoutes.gameSetup, extra: GameMode.challenge),
    ),
    GameModeCard(
      icon: Icons.style_rounded,
      title: 'Custom Pack',
      subtitle: 'Play your own questions',
      onTap: () => context.go(AppRoutes.packs),
    ),
  ];
}