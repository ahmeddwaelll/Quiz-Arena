import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/responsive/responsive_layout.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/voice_command_button.dart';
import '../../auth/repositories/auth_repository.dart';
import '../repositories/leaderboard_repository.dart';
import '../viewmodels/leaderboard_view_model.dart';
import 'widgets/podium.dart';
import 'widgets/ranking_tile.dart';

class LeaderboardPage extends StatelessWidget {
  const LeaderboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => LeaderboardViewModel(
        context.read<LeaderboardRepository>(),
        context.read<AuthRepository>().currentPlayer,
      )..load(),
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
    if (model.loading && entries.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (model.failed) {
      return EmptyState(
        icon: Icons.cloud_off_rounded,
        title: 'Rankings unavailable',
        message: "You're offline. Connect to see the leaderboards.",
        actionLabel: 'Retry',
        onAction: model.refresh,
      );
    }
    final podium = Padding(
      padding: EdgeInsets.all(spacing.md),
      child: Column(
        children: [
          if (model.selectedTab == LeaderboardTab.weekly)
            Padding(
              padding: EdgeInsets.only(bottom: spacing.sm),
              child: Chip(
                avatar: const Icon(Icons.schedule_rounded),
                label: Text(model.resetLabel),
              ),
            ),
          if (entries.isEmpty)
            const EmptyState(
              icon: Icons.emoji_events_outlined,
              title: 'No scores yet',
              message: 'The first score will appear here.',
            )
          else
            Podium(entries: entries.take(3).toList()),
        ],
      ),
    );
    final currentRank = Padding(
      padding: EdgeInsets.all(spacing.sm),
      child: Card(
        color: context.colors.primaryContainer,
        clipBehavior: Clip.antiAlias,
        child: model.currentUserEntry == null
            ? ListTile(
                leading: Icon(
                  model.guest ? Icons.person_add_alt_1 : Icons.sports_esports,
                ),
                title: Text(
                  model.guest
                      ? 'Create an account to join the leaderboards'
                      : 'Play a game to get on the board',
                ),
              )
            : RankingTile(
                key: const ValueKey('your-rank'),
                entry: model.currentUserEntry!,
              ),
      ),
    );
    final rankingRows = SliverList.builder(
      itemCount: entries.length > 3 ? entries.length - 3 : 0,
      itemBuilder: (context, index) => RankingTile(entry: entries[index + 3]),
    );

    final stacked = Column(
      children: [
        Expanded(
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            key: ValueKey((model.selectedTab, 'phone')),
            slivers: [
              SliverToBoxAdapter(child: podium),
              rankingRows,
            ],
          ),
        ),
        currentRank,
      ],
    );
    return RefreshIndicator(
      onRefresh: model.refresh,
      child: ResponsiveLayout(
        phone: stacked,
        wide: entries.length <= 3
            ? stacked
            : Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [podium, currentRank],
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      key: ValueKey((model.selectedTab, 'wide')),
                      slivers: [rankingRows],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
