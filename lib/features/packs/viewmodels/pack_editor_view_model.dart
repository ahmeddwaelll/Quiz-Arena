import 'package:flutter/foundation.dart';

import '../models/question_pack.dart';

/// One question being written in the editor.
class DraftQuestion {
  DraftQuestion({
    required this.id,
    this.text = '',
    List<String>? options,
    this.correctIndex,
  }) : options = options ?? List.filled(4, '');

  /// Never reused, so the text fields keep the right text even after a
  /// question above them is deleted.
  final int id;
  String text;

  /// Always four options (A–D).
  final List<String> options;

  /// null until the user picks the correct answer.
  int? correctIndex;

  /// Req #4 rule: question text, four different non-empty options and
  /// exactly one correct answer.
  bool get isComplete {
    final trimmed = options.map((o) => o.trim().toLowerCase()).toList();
    return text.trim().isNotEmpty &&
        trimmed.every((o) => o.isNotEmpty) &&
        trimmed.toSet().length == 4 &&
        correctIndex != null;
  }
}

/// Everything typed in the Pack Editor, so it survives rotation.
class PackEditorViewModel extends ChangeNotifier {
  /// [pack] = edit that pack (with dummy questions), null = new pack.
  PackEditorViewModel([QuestionPack? pack])
    : isEditing = pack != null,
      _name = pack?.name ?? '',
      _description = pack?.description ?? '',
      _category = pack?.category ?? packCategories.first {
    if (pack != null) {
      // MS1: the real questions come from storage in MS2.
      _questions.addAll([
        DraftQuestion(
          id: _nextId++,
          text: 'Which planet is known as the Red Planet?',
          options: ['Venus', 'Mars', 'Jupiter', 'Mercury'],
          correctIndex: 1,
        ),
        DraftQuestion(
          id: _nextId++,
          text: 'What is the largest ocean on Earth?',
          options: ['Atlantic', 'Indian', 'Arctic', 'Pacific'],
          correctIndex: 3,
        ),
      ]);
    }
  }

  final bool isEditing;

  int _nextId = 0;

  String _name;
  String get name => _name;

  String _description;
  String get description => _description;

  String _category;
  String get category => _category;

  final List<DraftQuestion> _questions = [];
  List<DraftQuestion> get questions => List.unmodifiable(_questions);

  int? _selectedQuestionIndex;
  int? get selectedQuestionIndex => _selectedQuestionIndex;
  DraftQuestion? get selectedQuestion => _selectedQuestionIndex == null
      ? null
      : _questions[_selectedQuestionIndex!];

  bool _hasUnsavedChanges = false;
  bool get hasUnsavedChanges => _hasUnsavedChanges;

  /// Marks the pack as changed and redraws listeners.
  void _changed() {
    _hasUnsavedChanges = true;
    notifyListeners();
  }

  void setName(String value) {
    _name = value;
    _changed();
  }

  void setDescription(String value) {
    _description = value;
    _changed();
  }

  void setCategory(String value) {
    _category = value;
    _changed();
  }

  /// Adds an empty question and selects it. Returns its index.
  int addQuestion() {
    _questions.add(DraftQuestion(id: _nextId++));
    _selectedQuestionIndex = _questions.length - 1;
    _changed();
    return _selectedQuestionIndex!;
  }

  void removeQuestion(int index) {
    _questions.removeAt(index);
    // Keep the selection pointing at the same question (or nothing).
    final selected = _selectedQuestionIndex;
    if (selected == index) {
      _selectedQuestionIndex = null;
    } else if (selected != null && selected > index) {
      _selectedQuestionIndex = selected - 1;
    }
    _changed();
  }

  void selectQuestion(int? index) {
    _selectedQuestionIndex = index;
    notifyListeners();
  }

  void setQuestionText(int q, String value) {
    _questions[q].text = value;
    _changed();
  }

  void setOption(int q, int option, String value) {
    _questions[q].options[option] = value;
    _changed();
  }

  void setCorrect(int q, int option) {
    _questions[q].correctIndex = option;
    _changed();
  }

  bool isComplete(int q) => _questions[q].isComplete;

  /// MS1: nothing is stored yet; only clears the unsaved flag.
  void save() {
    _hasUnsavedChanges = false;
    notifyListeners();
  }
}
