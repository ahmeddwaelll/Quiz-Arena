import 'package:flutter/material.dart';

/// A custom question pack, shown as a card on the Packs page.
class QuestionPack {
  const QuestionPack({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.questionCount,
    required this.author,
    required this.isMine,
  });

  final String id;
  final String name;
  final String description;
  final String category;
  final int questionCount;
  final String author;

  /// true = in "My packs" (can edit / delete), false = shared with me.
  final bool isMine;

  /// Dummy share code until packs are stored online (MS2).
  String get shareCode =>
      'QA-${id.toUpperCase().padRight(4, 'X').substring(0, 4)}';
}

/// Categories a pack can have (same names as the Open Trivia DB).
const List<String> packCategories = [
  'General Knowledge',
  'Science & Nature',
  'History',
  'Geography',
  'Sports',
  'Entertainment: Film',
  'Entertainment: Music',
  'Science: Computers',
];

/// Icon shown on a pack card for its category.
IconData categoryIcon(String category) => switch (category) {
  'Science & Nature' => Icons.science_rounded,
  'History' => Icons.account_balance_rounded,
  'Geography' => Icons.public_rounded,
  'Sports' => Icons.sports_soccer_rounded,
  'Entertainment: Film' => Icons.movie_rounded,
  'Entertainment: Music' => Icons.music_note_rounded,
  'Science: Computers' => Icons.computer_rounded,
  _ => Icons.lightbulb_rounded,
};
