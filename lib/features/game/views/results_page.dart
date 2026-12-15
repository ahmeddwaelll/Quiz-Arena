import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/responsive/responsive_layout.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/repositories/auth_repository.dart';
import '../../challenges/models/challenge.dart';
import '../models/game_config.dart';
import '../models/game_result.dart';
import 'widgets/results_review_card.dart';

class ResultsPage extends StatelessWidget {
  const ResultsPage({super.key, required this.result});

  final GameResult result;

  bool get _isPassAndPlay => result.config.mode == GameMode.passAndPlay;
  bool get _isChallenge => result.config.mode == GameMode.challenge;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Results'),
      ),
      body: SafeArea(
        child: ResponsiveLayout(
          phone: _buildPhone(context),
          wide: _buildWide(context),
        ),
      ),
    );
  }

  Widget _buildPhone(BuildContext context) {
    return ListView(
      padding: EdgeInsets.all(context.spacing.md),
      children: [
        _buildSummary(context),
        SizedBox(height: context.spacing.lg),
        Text('Review answers', style: context.textStyles.titleMedium),
        SizedBox(height: context.spacing.sm),
        for (int i = 0; i < result.answers.length; i++) _buildReviewCard(context, i),
      ],
    );
  }

  Widget _buildWide(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(context.spacing.md),
            child: _buildSummary(context),
          ),
        ),
        Expanded(
          flex: 3,
          child: ListView(
            padding: EdgeInsets.all(context.spacing.md),
            children: [
              Text('Review answers', style: context.textStyles.titleMedium),
              SizedBox(height: context.spacing.sm),
              for (int i = 0; i < result.answers.length; i++) _buildReviewCard(context, i),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummary(BuildContext context) {
    final gap = SizedBox(height: context.spacing.md);
    final isGuest = context.read<AuthRepository>().currentPlayer?.isGuest ?? false;

    return Column(
      children: [
        if (_isPassAndPlay) _buildRanking(context) else _buildScore(context),
        gap,
        Text(_message(), style: context.textStyles.headlineSmall),
        if (_isChallenge) ...[
          gap,
          _buildChallengeCard(context),
        ],
        if (isGuest) ...[
          gap,
          Text(
            'Playing as a guest: create an account to appear on the leaderboards.',
            style: context.textStyles.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
        gap,
        _buildStats(context),
        gap,
        _buildButtons(context),
      ],
    );
  }

  Widget _buildScore(BuildContext context) {
    return Column(
      children: [
        Text(
          '${result.scores['You'] ?? 0}',
          style: context.textStyles.displayLarge?.copyWith(color: context.colors.primary),
        ),
        Text('points', style: context.textStyles.bodyMedium),
      ],
    );
  }

  Widget _buildRanking(BuildContext context) {
    const medals = ['🥇', '🥈', '🥉', '4.'];

    final entries = result.scores.entries.toList();
    entries.sort((a, b) => b.value.compareTo(a.value));

    return Column(
      children: [
        for (int i = 0; i < entries.length; i++)
          Card(
            color: i == 0 ? context.colors.tertiaryContainer : null,
            child: ListTile(
              leading: Text(medals[i], style: context.textStyles.titleLarge),
              title: Text(entries[i].key),
              trailing: Text('${entries[i].value}', style: context.textStyles.titleLarge),
              textColor: i == 0 ? context.colors.onTertiaryContainer : null,
            ),
          ),
      ],
    );
  }

  Widget _buildChallengeCard(BuildContext context) {
    final config = result.config;
    final opponent = config.opponentName ?? 'Friend';
    final textColor = context.colors.onTertiaryContainer;
    final bigText = context.textStyles.titleLarge?.copyWith(color: textColor);
    final smallText = context.textStyles.titleMedium?.copyWith(color: textColor);

    final List<Widget> lines;
    if (config.challengeId == null) {
      // I sent a new challenge: my friend hasn't played it yet.
      lines = [
        Text('Challenge sent to $opponent', style: bigText),
        Text(
          "You'll see the result in your Profile once they play.",
          style: smallText,
          textAlign: TextAlign.center,
        ),
      ];
    } else {
      // I answered my friend's challenge: compare the two scores.
      final myScore = result.scores['You'] ?? 0;
      final opponentScore = config.opponentScore ?? 0;
      final outcome = switch (compareScores(myScore, opponentScore)) {
        ChallengeOutcome.win => 'You win!',
        ChallengeOutcome.loss => '$opponent wins!',
        ChallengeOutcome.draw => "It's a draw!",
      };
      lines = [
        Text('You $myScore  vs  $opponent $opponentScore', style: smallText),
        Text(outcome, style: bigText),
      ];
    }

    return Card(
      color: context.colors.tertiaryContainer,
      child: Padding(
        padding: EdgeInsets.all(context.spacing.md),
        child: Column(children: lines),
      ),
    );
  }

  Widget _buildStats(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: context.spacing.sm,
      runSpacing: context.spacing.sm,
      children: [
        Chip(
          avatar: Icon(Icons.check_circle_rounded, color: context.gameColors.correct),
          label: Text('Correct ${result.correctCount} / ${result.answers.length}'),
        ),
        Chip(
          label: Text('Accuracy ${(result.accuracy * 100).round()}%'),
        ),
        Chip(
          avatar: const Icon(Icons.timer_rounded),
          label: Text('Time ${_formatTime(result.totalTime)}'),
        ),
        if (!_isPassAndPlay)
          Chip(
            avatar: Icon(Icons.local_fire_department_rounded, color: context.colors.tertiary),
            label: Text('Best streak ${result.bestStreak}'),
          ),
      ],
    );
  }

  Widget _buildButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            onPressed: () {
              final router = GoRouter.of(context);
              router.go(AppRoutes.home);
              WidgetsBinding.instance.addPostFrameCallback((_) {
                router.push(AppRoutes.gameSetup, extra: result.config.mode);
              });
            },
            icon: const Icon(Icons.replay_rounded),
            label: const Text('Play again'),
          ),
        ),
        SizedBox(width: context.spacing.sm),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => context.go(AppRoutes.home),
            icon: const Icon(Icons.home_rounded),
            label: const Text('Home'),
          ),
        ),
      ],
    );
  }

  Widget _buildReviewCard(BuildContext context, int i) {
    return Padding(
      padding: EdgeInsets.only(bottom: context.spacing.sm),
      child: ResultsReviewCard(number: i + 1, answer: result.answers[i]),
    );
  }

  String _message() {
    if (result.accuracy >= 0.8) return 'Amazing!';
    if (result.accuracy >= 0.5) return 'Nice work!';
    return 'Keep practising!';
  }

  /// 151 seconds → "2:31".
  String _formatTime(Duration time) {
    final minutes = time.inMinutes;
    final seconds = time.inSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}
