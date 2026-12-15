import 'package:flutter/foundation.dart';

import '../../../core/sync/connectivity_service.dart';
import '../../game/models/question.dart';
import '../models/question_pack.dart';
import '../repositories/pack_repository.dart';

/// State of the Packs page: selected tab and both pack lists.
class PacksViewModel extends ChangeNotifier {
  PacksViewModel(this._repository, {this.isGuest = false, this.connectivity});

  final PackRepository _repository;

  // Firestore answers from its cache when offline instead of failing, so
  // the network is checked first to tell the user.
  final ConnectivityService? connectivity;

  Future<bool> _offline() async => !(await connectivity?.isOnline() ?? true);

  /// Guests can't share packs (they have no nickname to share from).
  final bool isGuest;

  int _selectedTab = 0;
  int get selectedTab => _selectedTab;

  bool _loading = true;
  bool get loading => _loading;

  /// Set when the lists couldn't be read; the page shows it with Retry.
  String? _error;
  String? get error => _error;

  /// Set when "Shared with me" couldn't be refreshed (e.g. offline):
  /// the page still shows the packs saved on the phone.
  String? _sharedError;
  String? get sharedError => _sharedError;

  List<QuestionPack> _myPacks = [];
  List<QuestionPack> get myPacks => List.unmodifiable(_myPacks);

  List<QuestionPack> _sharedPacks = [];
  List<QuestionPack> get sharedPacks => List.unmodifiable(_sharedPacks);

  bool _sharedRefreshed = false;

  // Remembered so the SnackBar's "Undo" can save the pack again.
  QuestionPack? _lastDeleted;
  List<Question> _lastDeletedQuestions = [];

  /// Reads both lists from the phone.
  Future<void> load() async {
    try {
      _myPacks = await _repository.myPacks();
      _sharedPacks = await _repository.sharedPacks();
      _error = null;
    } catch (e) {
      _error = 'Could not load your packs. $e';
    }
    _loading = false;
    notifyListeners();
  }

  void selectTab(int index) {
    if (index == _selectedTab) return;
    _selectedTab = index;
    notifyListeners();
    // The first time "Shared with me" opens, ask Firestore for new packs.
    if (index == 1 && !_sharedRefreshed) refreshShared();
  }

  /// Pulls packs friends shared with me (pull-to-refresh on that tab).
  Future<void> refreshShared() async {
    _sharedRefreshed = true;
    if (await _offline()) {
      _sharedError = "You're offline: showing the packs saved on this phone.";
      return load();
    }
    try {
      await _repository.refreshShared();
      _sharedError = null;
    } catch (_) {
      // Usually no connection, but not always, so the note doesn't guess.
      _sharedError = "Couldn't check for new shared packs: showing the ones on this phone.";
    }
    await load();
  }

  Future<void> deletePack(QuestionPack pack) async {
    _lastDeletedQuestions = await _repository.getQuestions(pack.id);
    _lastDeleted = pack;
    await _repository.deletePack(pack.id);
    await load();
  }

  Future<void> undoDelete() async {
    final pack = _lastDeleted;
    if (pack == null) return;
    _lastDeleted = null;
    // Same id, so it comes back as the same pack.
    await _repository.savePack(pack, _lastDeletedQuestions);
    await load();
  }

  /// Adds the pack with this share code to "Shared with me".
  /// Returns null when it worked, otherwise the message to show.
  Future<String?> importByCode(String code) async {
    if (await _offline()) return "You're offline. Try again when connected.";
    try {
      await _repository.importByCode(code);
      await load();
      return null;
    } on PackException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not add the pack. Check your connection.';
    }
  }

  /// Shares [pack] with friends by nickname and returns its share code.
  /// Throws [PackException] with a message to show.
  Future<String> share(QuestionPack pack, List<String> nicknames) async {
    try {
      final code = await _repository.share(pack.id, nicknames);
      await load();
      return code;
    } on PackException {
      rethrow;
    } catch (_) {
      throw const PackException(
        'Could not share the pack. Check your connection.',
      );
    }
  }
}
