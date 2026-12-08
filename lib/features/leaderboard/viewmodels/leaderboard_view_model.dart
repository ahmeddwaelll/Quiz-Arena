import 'package:flutter/foundation.dart';

import '../models/leaderboard_entry.dart';

enum LeaderboardTab { global, weekly }

class LeaderboardViewModel extends ChangeNotifier {
  static const _names = [
    'Mariam Adel',
    'Omar Nabil',
    'Lina Samir',
    'Nour Tarek',
    'Yara Ali',
    'Karim Saad',
    'Farah Amin',
    'Ziad Ashraf',
    'Salma Hany',
    'Adam Fady',
    'Hana Mostafa',
    'Hassan Tamer',
    'Malak Sherif',
    'Ali Amr',
    'Mona Rami',
    'Seif Mohamed',
    'Nada Khaled',
    'Amira Hossam',
    'Tarek Osama',
    'Basma Sameh',
  ];

  static final globalEntries = _rankings(weekly: false);
  static final weeklyEntries = _rankings(weekly: true);

  static const _globalUser = LeaderboardEntry(
    rank: 27,
    nickname: 'You',
    score: 1480,
    gamesPlayed: 48,
    isCurrentUser: true,
  );
  static const _weeklyUser = LeaderboardEntry(
    rank: 8,
    nickname: 'You',
    score: 715,
    gamesPlayed: 7,
    isCurrentUser: true,
  );

  LeaderboardTab _selectedTab = LeaderboardTab.global;
  LeaderboardTab get selectedTab => _selectedTab;

  List<LeaderboardEntry> get entries =>
      selectedTab == LeaderboardTab.global ? globalEntries : weeklyEntries;

  LeaderboardEntry get currentUserEntry =>
      selectedTab == LeaderboardTab.global ? _globalUser : _weeklyUser;

  void selectTab(LeaderboardTab tab) {
    if (_selectedTab == tab) return;
    _selectedTab = tab;
    notifyListeners();
  }

  static List<LeaderboardEntry> _rankings({required bool weekly}) {
    return List.unmodifiable(
      List.generate(_names.length, (index) {
        final rank = index + 1;
        if (weekly && rank == _weeklyUser.rank) return _weeklyUser;
        return LeaderboardEntry(
          rank: rank,
          nickname: _names[weekly ? (_names.length - 1 - index) : index],
          score: weekly ? 995 - index * 40 : 6800 - index * 190,
          gamesPlayed: weekly ? 15 - index ~/ 2 : 94 - index * 2,
        );
      }),
    );
  }
}
