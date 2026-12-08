import 'package:flutter/foundation.dart';

import '../models/question_pack.dart';

/// State of the Packs page: selected tab and both pack lists.
/// MS1: dummy data only; packs are stored online in MS2.
class PacksViewModel extends ChangeNotifier {
  int _selectedTab = 0;
  int get selectedTab => _selectedTab;

  final List<QuestionPack> _myPacks = [
    const QuestionPack(
      id: 'm1',
      name: 'My Movie Pack',
      description: 'Classic films, famous quotes and Oscar winners.',
      category: 'Entertainment: Film',
      questionCount: 12,
      author: 'You',
      isMine: true,
    ),
    const QuestionPack(
      id: 'm2',
      name: 'Space Facts',
      description: 'Planets, stars and the missions that reached them.',
      category: 'Science & Nature',
      questionCount: 15,
      author: 'You',
      isMine: true,
    ),
    const QuestionPack(
      id: 'm3',
      name: 'Ancient Egypt',
      description: 'Pharaohs, pyramids and everyday life on the Nile.',
      category: 'History',
      questionCount: 10,
      author: 'You',
      isMine: true,
    ),
    const QuestionPack(
      id: 'm4',
      name: 'Capitals of the World',
      description: 'Can you name the capital of every country?',
      category: 'Geography',
      questionCount: 20,
      author: 'You',
      isMine: true,
    ),
    const QuestionPack(
      id: 'm5',
      name: 'Coding Basics',
      description: 'Languages, algorithms and computer history.',
      category: 'Science: Computers',
      questionCount: 8,
      author: 'You',
      isMine: true,
    ),
  ];

  final List<QuestionPack> _sharedPacks = [
    const QuestionPack(
      id: 's1',
      name: 'Football Legends',
      description: 'World Cups, record scorers and famous clubs.',
      category: 'Sports',
      questionCount: 14,
      author: 'Ezz',
      isMine: false,
    ),
    const QuestionPack(
      id: 's2',
      name: '90s Hits',
      description: 'Bands, albums and songs from the nineties.',
      category: 'Entertainment: Music',
      questionCount: 10,
      author: 'Youssef',
      isMine: false,
    ),
    const QuestionPack(
      id: 's3',
      name: 'Human Body',
      description: 'Bones, organs and how it all works together.',
      category: 'Science & Nature',
      questionCount: 12,
      author: 'Resha',
      isMine: false,
    ),
    const QuestionPack(
      id: 's4',
      name: 'Mixed Trivia',
      description: 'A bit of everything for a quick warm-up.',
      category: 'General Knowledge',
      questionCount: 25,
      author: 'Wello',
      isMine: false,
    ),
    const QuestionPack(
      id: 's5',
      name: 'Rivers & Mountains',
      description: 'The longest rivers and highest peaks on Earth.',
      category: 'Geography',
      questionCount: 9,
      author: 'Ezz',
      isMine: false,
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
    _sharedPacks.insert(
      0,
      QuestionPack(
        id: 'i${_sharedPacks.length}',
        name: 'Pack $trimmed',
        description: 'Imported with a share code.',
        category: 'General Knowledge',
        questionCount: 10,
        author: 'Friend',
        isMine: false,
      ),
    );
    notifyListeners();
    return true;
  }
}
