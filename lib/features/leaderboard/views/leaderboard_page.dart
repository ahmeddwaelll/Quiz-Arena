import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/responsive/responsive_layout.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/voice_command_button.dart';
import '../viewmodels/leaderboard_view_model.dart';
import 'widgets/podium.dart';
import 'widgets/ranking_tile.dart';

class LeaderboardPage extends StatelessWidget {
  const LeaderboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LeaderboardViewModel(),
      child: const _LeaderboardView(),
    );
  }
}

class _LeaderboardView extends StatefulWidget {
  const _LeaderboardView();

  @override
  State<_LeaderboardView> createState() => _LeaderboardViewState();
}

class _LeaderboardViewState extends State<_LeaderboardView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    final model = context.read<LeaderboardViewModel>();
    _tabs = TabController(
      length: LeaderboardTab.values.length,
      initialIndex: model.selectedTab.index,
      vsync: this,
    )..addListener(_syncTab);
  }

  void _syncTab() {
    context.read<LeaderboardViewModel>().selectTab(
      LeaderboardTab.values[_tabs.index],
    );
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leaderboards'),
        actions: const [VoiceCommandButton()],
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Global'),
            Tab(text: 'Weekly'),
          ],
        ),
      ),
      body: const SafeArea(top: false, child: _Rankings()),
    );
  }
}

class _Rankings extends StatelessWidget {
  const _Rankings();

  @override
  Widget build(BuildContext context) {
    final model = context.watch<LeaderboardViewModel>();
    final entries = model.entries;
    final spacing = context.spacing;
    final podium = Padding(
      padding: EdgeInsets.all(spacing.md),
      child: Column(
        children: [
          if (model.selectedTab == LeaderboardTab.weekly)
            Padding(
              padding: EdgeInsets.only(bottom: spacing.sm),
              child: Chip(
                avatar: const Icon(Icons.schedule_rounded),
                label: const Text('Resets in 3 days'),
              ),
            ),
          Podium(entries: entries.take(3).toList()),
        ],
      ),
    );
    final currentRank = Padding(
      padding: EdgeInsets.all(spacing.sm),
      child: Card(
        color: context.colors.primaryContainer,
        clipBehavior: Clip.antiAlias,
        child: RankingTile(
          key: const ValueKey('your-rank'),
          entry: model.currentUserEntry,
        ),
      ),
    );
    final rankingRows = SliverList.builder(
      itemCount: entries.length - 3,
      itemBuilder: (context, index) => RankingTile(entry: entries[index + 3]),
    );

    return ResponsiveLayout(
      phone: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              key: ValueKey((model.selectedTab, 'phone')),
              slivers: [
                SliverToBoxAdapter(child: podium),
                rankingRows,
              ],
            ),
          ),
          currentRank,
        ],
      ),
      wide: Row(
        children: [
          Expanded(flex: 2, child: ListView(children: [podium, currentRank])),
          Expanded(
            flex: 3,
            child: CustomScrollView(
              key: ValueKey((model.selectedTab, 'wide')),
              slivers: [rankingRows],
            ),
          ),
        ],
      ),
    );
  }
}
