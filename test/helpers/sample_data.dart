import 'package:quiz_arena/features/auth/models/player.dart';
import 'package:quiz_arena/features/game/models/question.dart';
import 'package:quiz_arena/features/packs/models/question_pack.dart';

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

/// [count] complete questions: 'Question 0', 'Question 1', ...
List<Question> sampleQuestions(int count, {String category = 'History'}) => [
  for (var i = 0; i < count; i++)
    Question(
      text: 'Question $i',
      options: ['A$i', 'B$i', 'C$i', 'D$i'],
      correctIndex: i % 4,
      category: category,
      difficulty: 'custom',
    ),
];

/// A pack of mine (or shared with me when [isMine] is false).
QuestionPack samplePack({
  String id = 'p1',
  String name = 'Space Facts',
  int questionCount = 5,
  bool isMine = true,
}) => QuestionPack(
  id: id,
  name: name,
  description: 'Planets and stars',
  category: 'Science & Nature',
  questionCount: questionCount,
  authorId: isMine ? 'u1' : 'u2',
  author: isMine ? 'sara' : 'ezz',
  isMine: isMine,
  createdAt: DateTime(2026, 12, 1),
  updatedAt: DateTime(2026, 12, 1),
);
