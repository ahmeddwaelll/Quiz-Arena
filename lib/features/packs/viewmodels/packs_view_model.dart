import 'package:flutter/foundation.dart';

import '../models/question_pack.dart';

/// State of the Packs page: selected tab and both pack lists.
/// MS1: dummy data only; packs are stored online in MS2.
class PacksViewModel extends ChangeNotifier {
  int _selectedTab = 0;
  int get selectedTab => _selectedTab;

  final List<QuestionPack> _myPacks = [
    QuestionPack(
      id: 'm1',
      name: 'My Movie Pack',
      description: 'Classic films, famous quotes and Oscar winners.',
      category: 'Entertainment: Film',
      questionCount: 12,
      authorId: 'me',
      author: 'You',
      isMine: true,
      createdAt: DateTime(2026, 12, 10),
      updatedAt: DateTime(2026, 12, 10),
    ),
    QuestionPack(
      id: 'm2',
      name: 'Space Facts',
      description: 'Planets, stars and the missions that reached them.',
      category: 'Science & Nature',
      questionCount: 15,
      authorId: 'me',
      author: 'You',
      isMine: true,
      createdAt: DateTime(2026, 12, 9),
      updatedAt: DateTime(2026, 12, 9),
    ),
    QuestionPack(
      id: 'm3',
      name: 'Ancient Egypt',
      description: 'Pharaohs, pyramids and everyday life on the Nile.',
      category: 'History',
      questionCount: 10,
      authorId: 'me',
      author: 'You',
      isMine: true,
      createdAt: DateTime(2026, 12, 8),
      updatedAt: DateTime(2026, 12, 8),
    ),
    QuestionPack(
      id: 'm4',
      name: 'Capitals of the World',
      description: 'Can you name the capital of every country?',
      category: 'Geography',
      questionCount: 20,
      authorId: 'me',
      author: 'You',
      isMine: true,
      createdAt: DateTime(2026, 12, 7),
      updatedAt: DateTime(2026, 12, 7),
    ),
    QuestionPack(
      id: 'm5',
      name: 'Coding Basics',
      description: 'Languages, algorithms and computer history.',
      category: 'Science: Computers',
      questionCount: 8,
      authorId: 'me',
      author: 'You',
      isMine: true,
      createdAt: DateTime(2026, 12, 6),
      updatedAt: DateTime(2026, 12, 6),
    ),
  ];

  final List<QuestionPack> _sharedPacks = [
    QuestionPack(
      id: 's1',
      name: 'Football Legends',
      description: 'World Cups, record scorers and famous clubs.',
      category: 'Sports',
      questionCount: 14,
      authorId: 'u-ezz',
      author: 'Ezz',
      isMine: false,
      createdAt: DateTime(2026, 12, 5),
      updatedAt: DateTime(2026, 12, 5),
    ),
    QuestionPack(
      id: 's2',
      name: '90s Hits',
      description: 'Bands, albums and songs from the nineties.',
      category: 'Entertainment: Music',
      questionCount: 10,
      authorId: 'u-youssef',
      author: 'Youssef',
      isMine: false,
      createdAt: DateTime(2026, 12, 4),
      updatedAt: DateTime(2026, 12, 4),
    ),
    QuestionPack(
      id: 's3',
      name: 'Human Body',
      description: 'Bones, organs and how it all works together.',
      category: 'Science & Nature',
      questionCount: 12,
      authorId: 'u-resha',
      author: 'Resha',
      isMine: false,
      createdAt: DateTime(2026, 12, 3),
      updatedAt: DateTime(2026, 12, 3),
    ),
    QuestionPack(
      id: 's4',
      name: 'Mixed Trivia',
      description: 'A bit of everything for a quick warm-up.',
      category: 'General Knowledge',
      questionCount: 25,
      authorId: 'u-wello',
      author: 'Wello',
      isMine: false,
      createdAt: DateTime(2026, 12, 2),
      updatedAt: DateTime(2026, 12, 2),
    ),
    QuestionPack(
      id: 's5',
      name: 'Rivers & Mountains',
      description: 'The longest rivers and highest peaks on Earth.',
      category: 'Geography',
      questionCount: 9,
      authorId: 'u-ezz',
      author: 'Ezz',
      isMine: false,
      createdAt: DateTime(2026, 12, 1),
      updatedAt: DateTime(2026, 12, 1),
    ),
  ];

  List<QuestionPack> get myPacks => List.unmodifiable(_myPacks);
  List<QuestionPack> get sharedPacks => List.unmodifiable(_sharedPacks);

  /// Friends listed in the share sheet (dummy).
  final List<String> friends = const ['Ezz', 'Youssef', 'Resha', 'Wello'];

  // Remembered so the SnackBar's "Undo" can put the pack back in place.
  QuestionPack? _lastDeleted;
  int? _lastDeletedIndex;

  void selectTab(int index) {
    if (index == _selectedTab) return;
    _selectedTab = index;
    notifyListeners();
  }

  void deletePack(QuestionPack pack) {
    final index = _myPacks.indexOf(pack);
    if (index == -1) return;
    _lastDeleted = _myPacks.removeAt(index);
    _lastDeletedIndex = index;
    notifyListeners();
  }

  void undoDelete() {
    final pack = _lastDeleted;
    final index = _lastDeletedIndex;
    if (pack == null || index == null) return;
    _myPacks.insert(index.clamp(0, _myPacks.length), pack);
    _lastDeleted = null;
    _lastDeletedIndex = null;
    notifyListeners();
  }

  /// Adds a (dummy) pack for the given share code.
  /// Returns false when the code is empty.
  bool importByCode(String code) {
    final trimmed = code.trim().toUpperCase();
    if (trimmed.isEmpty) return false;
    final now = DateTime.now();
    _sharedPacks.insert(
      0,
      QuestionPack(
        id: 'i${_sharedPacks.length}',
        name: 'Pack $trimmed',
        description: 'Imported with a share code.',
        category: 'General Knowledge',
        questionCount: 10,
        authorId: 'u-friend',
        author: 'Friend',
        isMine: false,
        shareCode: trimmed,
        createdAt: now,
        updatedAt: now,
      ),
    );
    notifyListeners();
    return true;
  }
}
