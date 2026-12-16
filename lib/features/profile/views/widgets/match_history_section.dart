import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../game/models/game_config.dart';
import '../../viewmodels/profile_view_model.dart';

class MatchHistorySection extends StatelessWidget {
  const MatchHistorySection({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileViewModel>();
    final localizations = MaterialLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Match history',
          actionLabel: profile.showAllHistory ? 'Show less' : 'See all',
          onAction: profile.matchHistory.length > 3
              ? profile.toggleHistory
              : null,
        ),
        if (profile.matchHistory.isEmpty)
          const ListTile(
            leading: Icon(Icons.history),
            title: Text('No matches yet'),
          ),
        for (final match in profile.visibleMatches)
          Card(
            child: ListTile(
              leading: Icon(switch (match.mode) {
                GameMode.solo => Icons.person_rounded,
                GameMode.passAndPlay => Icons.groups_rounded,
                GameMode.challenge => Icons.emoji_events_rounded,
                GameMode.customPack => Icons.style_rounded,
              }),
              title: Text(match.category),
              subtitle: Text(localizations.formatShortMonthDay(match.date)),
              trailing: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    localizations.formatDecimal(match.score),
                    style: context.textStyles.titleMedium,
                  ),
                  Text('${match.correctCount}/${match.questionCount} correct'),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
