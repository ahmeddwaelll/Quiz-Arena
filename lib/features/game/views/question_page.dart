import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/responsive/responsive_layout.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/sync/sync_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/voice_command_button.dart';
import '../models/game_config.dart';
import '../repositories/match_repository.dart';
import '../repositories/question_repository.dart';
import '../viewmodels/question_view_model.dart';
import 'widgets/question_answer_option.dart';
import 'widgets/question_card.dart';
import 'widgets/question_feedback.dart';
import 'widgets/question_lifelines.dart';
import 'widgets/question_timer.dart';
import 'widgets/question_turn_and_streak.dart';


class QuestionPage extends StatelessWidget {
  const QuestionPage({super.key, required this.config});

  final GameConfig config;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => QuestionViewModel(
        config,
        context.read<QuestionRepository>(),
        context.read<MatchRepository>(),
        context.read<SyncService>(),
      )..start(),
      child: const _QuestionView(),
    );
  }
}

class _QuestionView extends StatelessWidget {
  const _QuestionView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<QuestionViewModel>();
    final isPlaying =
        vm.phase == GamePhase.playing || vm.phase == GamePhase.finished;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _confirmQuit(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () => _confirmQuit(context),
          ),
          title: isPlaying
              ? Text('Question ${vm.questionNumber} / ${vm.totalQuestions}')
              : null,
          actions: [
            if (isPlaying) ...[
              Icon(Icons.star_rounded, color: context.colors.tertiary),
              Text('${vm.currentScore}', style: context.textStyles.titleLarge),
            ],
            const VoiceCommandButton(),
          ],
        ),
        body: SafeArea(child: _buildBody(context, vm)),
      ),
    );
  }

  Widget _buildBody(BuildContext context, QuestionViewModel vm) {
    switch (vm.phase) {
      case GamePhase.loading:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              SizedBox(height: context.spacing.md),
              Text('Getting questions…', style: context.textStyles.bodyLarge),
            ],
          ),
        );
      case GamePhase.error:
        return Column(
          children: [
            Expanded(
              child: EmptyState(
                icon: Icons.cloud_off_rounded,
                title: "Couldn't load questions",
                message: vm.errorMessage ?? '',
                actionLabel: 'Try again',
                onAction: vm.retry,
              ),
            ),
            TextButton(
              onPressed: () => context.go(AppRoutes.home),
              child: const Text('Back'),
            ),
            SizedBox(height: context.spacing.lg),
          ],
        );
      case GamePhase.playing:
      case GamePhase.finished:
        return Column(
          children: [
            LinearProgressIndicator(value: vm.progress),
            Expanded(
              child: ResponsiveLayout(
                phone: _buildPhone(context, vm),
                wide: _buildWide(context, vm),
              ),
            ),
          ],
        );
    }
  }

  Widget _buildPhone(BuildContext context, QuestionViewModel vm) {
    final gap = SizedBox(height: context.spacing.sm);

    return SingleChildScrollView(
      padding: EdgeInsets.all(context.spacing.md),
      child: Column(
        children: [
          _buildTurnAndStreak(vm),
          _buildTimer(vm),
          gap,
          QuestionCard(question: vm.currentQuestion),
          gap,
          for (int i = 0; i < 4; i++)
            Padding(
              padding: EdgeInsets.only(bottom: context.spacing.sm),
              child: _buildOption(vm, i),
            ),
          _buildButtons(context, vm),
        ],
      ),
    );
  }

  Widget _buildWide(BuildContext context, QuestionViewModel vm) {
    final gap = SizedBox(height: context.spacing.sm, width: context.spacing.sm);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(context.spacing.md),
            child: Column(
              children: [
                _buildTurnAndStreak(vm),
                _buildTimer(vm),
                gap,
                QuestionCard(question: vm.currentQuestion),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(context.spacing.md),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: _buildOption(vm, 0)),
                    gap,
                    Expanded(child: _buildOption(vm, 1)),
                  ],
                ),
                gap,
                Row(
                  children: [
                    Expanded(child: _buildOption(vm, 2)),
                    gap,
                    Expanded(child: _buildOption(vm, 3)),
                  ],
                ),
                gap,
                _buildButtons(context, vm),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimer(QuestionViewModel vm) {
    return QuestionTimer(
      remainingSeconds: vm.remainingSeconds,
      totalSeconds: QuestionViewModel.secondsPerQuestion,
    );
  }

  Widget _buildOption(QuestionViewModel vm, int index) {
    const letters = ['A', 'B', 'C', 'D'];

    return AnswerOptionButton(
      letter: letters[index],
      text: vm.currentQuestion.options[index],
      state: vm.optionState(index),
      onTap: () => vm.selectAnswer(index),
    );
  }

  Widget _buildTurnAndStreak(QuestionViewModel vm) {
    return QuestionTurnAndStreak(
      playerName: vm.isPassAndPlay ? vm.currentPlayer : null,
      streak: vm.currentStreak,
    );
  }

  Widget _buildButtons(BuildContext context, QuestionViewModel vm) {
    if (vm.isRevealed) {
      return QuestionFeedback(
        isTimeUp: vm.isTimeUp,
        answeredCorrectly: vm.answeredCorrectly,
        points: vm.lastPoints,
        isLastQuestion: vm.isLastQuestion,
        onNext: () {
          vm.next();
          _openResultsIfFinished(context, vm);
        },
      );
    }

    return QuestionLifelines(
      canUseFiftyFifty: vm.canUseFiftyFifty,
      canSkip: vm.canSkip,
      onFiftyFifty: () => vm.useFiftyFifty(),
      onSkip: () {
        vm.skip();
        _openResultsIfFinished(context, vm);
      },
    );
  }

  Future<void> _openResultsIfFinished(
    BuildContext context,
    QuestionViewModel vm,
  ) async {
    if (!vm.isFinished) return;
    final result = await vm.finish();
    if (context.mounted) context.go(AppRoutes.results, extra: result);
  }

  Future<void> _confirmQuit(BuildContext context) async {
    final quit = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Quit game?'),
        content: const Text('Your progress will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Quit'),
          ),
        ],
      ),
    );

    if (quit == true && context.mounted) {
      context.go(AppRoutes.home);
    }
  }
}
