import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../game/models/game_config.dart';
import '../../../challenges/models/challenge.dart';
import '../../viewmodels/profile_view_model.dart';

class ChallengesSection extends StatelessWidget {
  const ChallengesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileViewModel>();
    final received = profile.challengeTab == ChallengeTab.received;
    final challenges = profile.visibleChallenges;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(title: 'Challenges'),
        SizedBox(height: context.spacing.sm),
        if (profile.player.isGuest)
          const EmptyState(
            icon: Icons.people_outline,
            title: 'Create an account to challenge friends',
            message: 'Sign in to send and receive challenges.',
          )
        else if (profile.challengesLoading)
          const Center(child: CircularProgressIndicator())
        else if (profile.challengesFailed)
          EmptyState(
            icon: Icons.cloud_off,
            title: 'Connect to see your challenges',
            message: 'Check your connection and try again.',
            actionLabel: 'Retry',
            onAction: profile.refresh,
          )
        else ...[
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: SegmentedButton<ChallengeTab>(
              segments: const [
                ButtonSegment(
                  value: ChallengeTab.received,
                  label: Text('Received'),
                ),
                ButtonSegment(value: ChallengeTab.sent, label: Text('Sent')),
              ],
              selected: {profile.challengeTab},
              onSelectionChanged: (selection) =>
                  profile.selectChallengeTab(selection.single),
            ),
          ),
          SizedBox(height: context.spacing.sm),
          if (challenges.isEmpty)
            EmptyState(
              icon: Icons.emoji_events_outlined,
              title: received ? 'No received challenges' : 'No sent challenges',
              message: received
                  ? 'Challenges from friends will appear here.'
                  : 'Challenges you send will appear here.',
            ),
          for (final challenge in challenges)
            _ChallengeCard(challenge: challenge, received: received),
        ],
      ],
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  const _ChallengeCard({required this.challenge, required this.received});

  final Challenge challenge;
  final bool received;

  @override
  Widget build(BuildContext context) {
    final profile = context.read<ProfileViewModel>();
    final state = challenge.statusFor(profile.player.id);
    final friend = received ? challenge.fromNickname : challenge.toNickname;
    final (status, statusColor) = switch (state) {
      ChallengeStatus.newChallenge => ('New', context.colors.primary),
      ChallengeStatus.waiting => ('Waiting', context.colors.onSurfaceVariant),
      ChallengeStatus.won => ('You won', context.gameColors.correct),
      ChallengeStatus.draw => ('Draw', context.colors.primary),
      ChallengeStatus.lost => ('You lost', context.gameColors.wrong),
    };
    final initials = friend
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((name) => name.characters.first.toUpperCase())
        .join();
    final scoreLabel = received ? 'Their score' : 'Your score';

    return Card(
      child: Padding(
        padding: EdgeInsets.all(context.spacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(child: Text(initials)),
              title: Text(friend),
              subtitle: Text(
                '${challenge.category} · ${challenge.questionCount} questions\n'
                '$scoreLabel: ${challenge.fromScore}',
              ),
            ),
            Wrap(
              spacing: context.spacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Chip(
                  label: Text(status),
                  side: BorderSide(color: statusColor),
                ),
                if (received &&
                    state == ChallengeStatus.newChallenge &&
                    challenge.toId == profile.player.id)
                  IntrinsicWidth(
                    child: FilledButton(
                      onPressed: () async {
                        await context.push(
                          AppRoutes.question,
                          extra: GameConfig(
                            mode: GameMode.challenge,
                            challengeId: challenge.id,
                            opponentId: challenge.fromId,
                            opponentScore: challenge.fromScore,
                            difficulty: challenge.difficulty,
                            opponentName: friend,
                            category: challenge.category,
                            questionCount: challenge.questionCount,
                          ),
                        );
                        if (context.mounted) await profile.refresh();
                      },
                      child: const Text('Play'),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
