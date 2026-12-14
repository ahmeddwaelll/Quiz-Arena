import 'package:quiz_arena/features/auth/models/player.dart';

// More samples (API responses, Questions, GameConfigs) come once those
// classes are on main.

/// A signed-in player with an account.
final samplePlayer = Player(
  id: 'u1',
  nickname: 'sara',
  email: 'a@b.c',
  isGuest: false,
  createdAt: DateTime(2026, 12, 1),
);

/// A guest (no nickname of their own, can't share packs).
final sampleGuest = Player(
  id: 'g1',
  nickname: 'Guest',
  isGuest: true,
  createdAt: DateTime(2026, 12, 1),
);
