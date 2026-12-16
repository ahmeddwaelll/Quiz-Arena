import 'package:flutter/foundation.dart';

import '../../../core/utils/ids.dart';
import '../../auth/models/player.dart';
import '../models/leaderboard_entry.dart';
import '../repositories/leaderboard_repository.dart';

enum LeaderboardTab { global, weekly }

class _Board {
  List<LeaderboardEntry> entries = const [];
  LeaderboardEntry? mine;
  bool loading = false;
  bool failed = false;
  String? week;
}

class LeaderboardViewModel extends ChangeNotifier {
  LeaderboardViewModel(this._repository, this._player);

  final LeaderboardRepository _repository;
  final Player? _player;
  final _boards = {for (final tab in LeaderboardTab.values) tab: _Board()};
  bool _disposed = false;
  LeaderboardTab _selected = LeaderboardTab.global;
  LeaderboardTab get selectedTab => _selected;
  _Board get _board => _boards[_selected]!;
  bool get guest => _player?.isGuest ?? true;
  bool get loading => _board.loading;
  bool get failed => _board.failed;
  List<LeaderboardEntry> get entries => _board.entries;
  LeaderboardEntry? get currentUserEntry => _board.mine;

  String get resetLabel {
    final days = 8 - DateTime.now().weekday;
    return days == 1 ? 'Resets tomorrow' : 'Resets in $days days';
  }

  void selectTab(LeaderboardTab tab) {
    if (_selected == tab) return;
    _selected = tab;
    if (tab == LeaderboardTab.weekly &&
        _board.week != weekIdFor(DateTime.now())) {
      refresh();
    }
    notifyListeners();
  }

  Future<void> load() async {
    await Future.wait(LeaderboardTab.values.map(_load));
  }

  Future<void> refresh() => _load(_selected);

  Future<void> _load(LeaderboardTab tab) async {
    final board = _boards[tab]!;
    if (board.loading) return;
    board.loading = true;
    board.failed = false;
    notifyListeners();
    final global = tab == LeaderboardTab.global;
    final week = weekIdFor(DateTime.now());
    board.week = week;
    try {
      final uid = guest ? null : _player!.id;
      final (rows, mine) = await (
        global ? _repository.topGlobal() : _repository.topWeekly(week),
        uid == null
            ? Future<LeaderboardEntry?>.value()
            : global
            ? _repository.myGlobal(uid)
            : _repository.myWeekly(uid, week),
      ).wait;
      board.mine = mine;
      board.entries = [
        for (final row in rows)
          if (uid != null && row.uid == uid)
            LeaderboardEntry(
              uid: uid,
              rank: row.rank,
              nickname: row.nickname,
              score: row.score,
              gamesPlayed: row.gamesPlayed,
              isCurrentUser: true,
            )
          else
            row,
      ];
    } catch (_) {
      board.failed = true;
    } finally {
      board.loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
