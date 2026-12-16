import 'package:flutter/foundation.dart';

import '../../game/models/question.dart';
import '../models/question_pack.dart';
import '../repositories/pack_repository.dart';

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

  bool get isComplete => isCompleteQuestion(text, options, correctIndex);
}

/// Everything typed in the Pack Editor, so it survives rotation.
class PackEditorViewModel extends ChangeNotifier {
  /// [pack] = edit that pack, null = new pack. Call [load] next.
  PackEditorViewModel(this._repository, [this._pack])
    : isEditing = _pack != null,
      _name = _pack?.name ?? '',
      _description = _pack?.description ?? '',
      _category = _pack?.category ?? packCategories.first;

  final PackRepository _repository;
  final QuestionPack? _pack;

  /// true while an existing pack's questions are read.
  bool _loading = false;
  bool get loading => _loading;

  /// Why the last save or load failed, shown to the user.
  String? _error;
  String? get error => _error;

  bool _saving = false;
  bool get saving => _saving;

  /// Reads the questions of the pack being edited.
  Future<void> load() async {
    final pack = _pack;
    if (pack == null) return;
    _loading = true;
    notifyListeners();
    try {
      for (final q in await _repository.getQuestions(pack.id)) {
        _questions.add(
          DraftQuestion(
            id: _nextId++,
            text: q.text,
            options: List.of(q.options),
            correctIndex: q.correctIndex,
          ),
        );
      }
    } catch (e) {
      _error = 'Could not load the questions. $e';
    }
    _loading = false;
    notifyListeners();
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

  /// Saves the pack and its questions. Returns false and sets [error]
  /// when something is missing or the save failed.
  Future<bool> save() async {
    if (_name.trim().isEmpty) {
      _error = 'Give the pack a name';
      notifyListeners();
      return false;
    }
    _saving = true;
    _error = null;
    notifyListeners();
    final now = DateTime.now();
    final pack = QuestionPack(
      id: _pack?.id ?? '', // empty = new pack
      name: _name.trim(),
      description: _description.trim(),
      category: _category,
      questionCount: _questions.length,
      authorId: _pack?.authorId ?? '',
      author: _pack?.author ?? '',
      isMine: true,
      shareCode: _pack?.shareCode,
      createdAt: _pack?.createdAt ?? now,
      updatedAt: now,
    );
    try {
      await _repository.savePack(pack, [
        for (final q in _questions)
          Question(
            text: q.text,
            options: q.options,
            correctIndex: q.correctIndex ?? -1, // incomplete: rejected
            category: _category,
            difficulty: 'custom',
          ),
      ]);
      _hasUnsavedChanges = false;
      return true;
    } on PackException catch (e) {
      _error = e.message;
      return false;
    } catch (e) {
      _error = 'Could not save the pack. $e';
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }
}
