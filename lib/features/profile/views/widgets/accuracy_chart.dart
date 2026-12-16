import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/section_header.dart';
import '../../viewmodels/profile_view_model.dart';

class AccuracyChart extends StatelessWidget {
  const AccuracyChart({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileViewModel>();
    final spacing = context.spacing;
    final localizations = MaterialLocalizations.of(context);

    return Card(
      child: Padding(
        padding: EdgeInsets.all(spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionHeader(title: 'Accuracy breakdown'),
            SizedBox(height: spacing.sm),
            SegmentedButton<AccuracyMode>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: AccuracyMode.byCategory,
                  label: Text('By category', textAlign: TextAlign.center),
                ),
                ButtonSegment(
                  value: AccuracyMode.lastSevenGames,
                  label: Text('Last 7 games', textAlign: TextAlign.center),
                ),
              ],
              selected: {profile.accuracyMode},
              onSelectionChanged: (selection) =>
                  profile.selectAccuracyMode(selection.single),
            ),
            if (profile.accuracyMode == AccuracyMode.byCategory
                ? profile.categoryAccuracy.isEmpty
                : profile.matchHistory.isEmpty)
              Padding(
                padding: EdgeInsets.only(top: spacing.md),
                child: const Text('Play a solo game to see your accuracy.'),
              )
            else if (profile.accuracyMode == AccuracyMode.byCategory)
              for (final category in profile.categoryAccuracy)
                _AccuracyBar(
                  label: category.category,
                  percent: category.percent,
                )
            else
              for (final match in profile.recentAccuracyMatches)
                _AccuracyBar(
                  label: localizations.formatShortDate(match.date),
                  percent: match.questionCount == 0
                      ? 0
                      : (100 * match.correctCount / match.questionCount)
                            .round(),
                ),
          ],
        ),
      ),
    );
  }
}

class _AccuracyBar extends StatelessWidget {
  const _AccuracyBar({required this.label, required this.percent});

  final String label;
  final int percent;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final percentage =
        '${MaterialLocalizations.of(context).formatDecimal(percent)}%';

    return Padding(
      padding: EdgeInsets.only(top: spacing.sm),
      child: Semantics(
        label: label,
        value: percentage,
        excludeSemantics: true,
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: Text(label)),
                SizedBox(width: spacing.sm),
                Text(percentage, style: context.textStyles.labelLarge),
              ],
            ),
            SizedBox(height: spacing.xs),
            LinearProgressIndicator(
              value: percent / 100,
              minHeight: spacing.sm,
              borderRadius: BorderRadius.circular(spacing.sm),
            ),
          ],
        ),
      ),
    );
  }
}
