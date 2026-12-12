import 'package:flutter/material.dart';

/// A custom question pack, shown as a card on the Packs page.
class QuestionPack {
  const QuestionPack({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.questionCount,
    required this.authorId,
    required this.author,
    required this.isMine,
    this.shareCode,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String description;
  final String category;
  final int questionCount;

  /// Player uid of whoever made the pack.
  final String authorId;

  /// Author's nickname, shown as "by ..." on shared packs.
  final String author;

  /// true = in "My packs" (can edit / delete), false = shared with me.
  final bool isMine;

  /// Code friends use to import the pack, e.g. 'QA-7F3K'.
  /// null until the pack has been shared once.
  final String? shareCode;

  final DateTime createdAt;

  /// Lists are sorted by this, newest first.
  final DateTime updatedAt;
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
