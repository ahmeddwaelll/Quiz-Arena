import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/responsive/responsive_layout.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/voice_command_button.dart';
import '../../game/models/game_config.dart';
import '../viewmodels/home_view_model.dart';
import 'widgets/daily_challenge_card.dart';
import 'widgets/game_mode_card.dart';
import 'widgets/streak_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HomeViewModel(),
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
      body: ResponsiveLayout(
        phone: _PhoneBody(vm: vm),
        wide: _WideBody(vm: vm),
      ),
    );
  }
}

class _PhoneBody extends StatelessWidget {
  const _PhoneBody({required this.vm});

  final HomeViewModel vm;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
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
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: context.spacing.md,
            crossAxisSpacing: context.spacing.md,
            childAspectRatio: 0.85,
            children: _modeCards(context),
          ),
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
    category: vm.dailyCategory,
    difficulty: vm.dailyDifficulty,
    questionCount: vm.dailyQuestionCount,
    timeLeft: vm.dailyTimeLeft,
    completed: vm.dailyCompleted,
    score: vm.dailyScore,
    onPlay: () => context.push(AppRoutes.gameSetup, extra: GameMode.solo),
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