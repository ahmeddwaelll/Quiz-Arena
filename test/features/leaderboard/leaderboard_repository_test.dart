import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/core/sync/pending_score.dart';
import 'package:quiz_arena/core/utils/ids.dart';
import 'package:quiz_arena/features/leaderboard/repositories/leaderboard_repository.dart';

void main() {
  late FakeFirebaseFirestore store;
  late LeaderboardRepository repository;
  final sunday = DateTime(2026, 12, 13, 23, 59);
  final monday = DateTime(2026, 12, 14);

  setUp(() {
    store = FakeFirebaseFirestore();
    repository = LeaderboardRepository(store);
  });

  Future<bool> upload(String id, int points, {DateTime? playedAt}) {
    final played = playedAt ?? sunday;
    return repository.uploadScore(
      PendingScore(
        matchId: id,
        playerId: 'p1',
        nickname: 'Ezz',
        score: points,
        weekId: weekIdFor(played),
        uploadScore: true,
        createdAt: played,
      ),
    );
  }

  Future<Map<String, dynamic>> read(String path) async =>
      (await store.doc(path).get()).data()!;

  const global = 'leaderboard_global/p1';
  const weekly = 'leaderboard_weekly/2026-12-07/entries/p1';

  test('LB-01 records the match and initializes both boards', () async {
    expect(await upload('m1', 300), isTrue);
    expect(await read('scores/m1'), {
      'uid': 'p1',
      'nickname': 'Ezz',
      'score': 300,
      'weekId': '2026-12-07',
      'createdAt': isA<Timestamp>(),
    });
    expect(await read(global), {
      'nickname': 'Ezz',
      'totalScore': 300,
      'gamesPlayed': 1,
      'updatedAt': isA<Timestamp>(),
    });
    expect(await read(weekly), {
      'nickname': 'Ezz',
      'bestScore': 300,
      'gamesPlayed': 1,
      'updatedAt': isA<Timestamp>(),
    });
  });

  test(
    'LB-02 retrying the same match ID leaves all documents unchanged',
    () async {
      await upload('m1', 300);
      final match = await read('scores/m1');
      final total = await read(global);
      final week = await read(weekly);
      expect(await upload('m1', 400), isFalse);
      expect(await read('scores/m1'), match);
      expect(await read(global), total);
      expect(await read(weekly), week);
    },
  );

  test('LB-03 weekly best only increases and every game counts', () async {
    await upload('m1', 300);
    expect((await read(weekly))['bestScore'], 300);
    await upload('m2', 200);
    expect((await read(weekly))['bestScore'], 300);
    await upload('m3', 400);
    final entry = await read(weekly);
    expect(entry['bestScore'], 400);
    expect(entry['gamesPlayed'], 3);
  });

  test('LB-04 global score adds points from both games', () async {
    await upload('m1', 300);
    await upload('m2', 200);
    final entry = await read(global);
    expect(entry['totalScore'], 500);
    expect(entry['gamesPlayed'], 2);
  });

  test('LB-05 late Sunday upload stays separate from Monday', () async {
    await upload('m2', 200, playedAt: monday);
    await upload('m1', 300, playedAt: sunday);
    final previous = await read(weekly);
    final current = await read('leaderboard_weekly/2026-12-14/entries/p1');
    expect(previous['bestScore'], 300);
    expect(previous['gamesPlayed'], 1);
    expect(current['bestScore'], 200);
    expect(current['gamesPlayed'], 1);
    expect((await read(global))['totalScore'], 500);
  });

  Future<void> seedBoards() async {
    final batch = store.batch();
    for (var i = 1; i <= 25; i++) {
      final player = {'nickname': 'Player $i', 'gamesPlayed': i + 2};
      batch.set(store.doc('leaderboard_global/u$i'), {
        ...player,
        'totalScore': i * 100,
      });
      batch.set(store.doc('leaderboard_weekly/2026-12-07/entries/u$i'), {
        ...player,
        'bestScore': 260 - i * 10,
      });
    }
    await batch.commit();
  }

  test('LB-06 both boards return the top 20 in score order', () async {
    await seedBoards();
    final allTime = await repository.topGlobal();
    final week = await repository.topWeekly('2026-12-07');
    expect(allTime, hasLength(20));
    expect(week, hasLength(20));
    for (var i = 0; i < 20; i++) {
      expect(allTime[i].rank, i + 1);
      expect(allTime[i].uid, 'u${25 - i}');
      expect(allTime[i].score, (25 - i) * 100);
      expect(week[i].rank, i + 1);
      expect(week[i].uid, 'u${i + 1}');
      expect(week[i].score, 250 - i * 10);
    }
    expect(allTime.first.nickname, 'Player 25');
    expect(allTime.first.gamesPlayed, 27);
    expect(await repository.topGlobal(limit: 3), hasLength(3));
    expect(await repository.topWeekly('2026-12-07', limit: 1), hasLength(1));
    expect(await repository.topWeekly('2026-12-14'), isEmpty);
  });

  test(
    'LB-07 personal ranks include ties and players outside the top 20',
    () async {
      await seedBoards();
      await store.doc('leaderboard_global/u20').update({'totalScore': 2100});
      final player = await repository.myGlobal('u21');
      expect(player?.rank, 5);
      expect(player?.uid, 'u21');
      expect(player?.isCurrentUser, isTrue);
      expect((await repository.myGlobal('u20'))?.rank, 5);
      expect((await repository.myGlobal('u1'))?.rank, 25);
      final weeklyPlayer = await repository.myWeekly('u21', '2026-12-07');
      expect(weeklyPlayer?.rank, 21);
      expect(weeklyPlayer?.score, 50);
      expect(weeklyPlayer?.isCurrentUser, isTrue);
      expect(await repository.myWeekly('u21', '2026-12-14'), isNull);
      expect(await repository.myGlobal('missing'), isNull);
    },
  );
}
