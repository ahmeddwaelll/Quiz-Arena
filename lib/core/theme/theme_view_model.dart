import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Holds the user's theme choice (light / dark / follow the system)
/// and saves it so it is restored on the next launch.
///
/// Provided at the top of the app in main.dart. Read it with
/// `context.watch<ThemeViewModel>()` and change it with
/// `context.read<ThemeViewModel>().setMode(...)`.
class ThemeViewModel extends ChangeNotifier {
  ThemeViewModel(this._prefs) : _mode = _load(_prefs);

  static const String _storageKey = 'theme_mode';

  final SharedPreferences _prefs;
  ThemeMode _mode;

  ThemeMode get mode => _mode;

  Future<void> setMode(ThemeMode mode) async {
    if (mode == _mode) return;
    _mode = mode;
    notifyListeners(); // redraw the app with the new theme right away
    await _prefs.setString(_storageKey, mode.name); // then save it
  }

  /// Reads the saved choice; falls back to the system setting the first time.
  static ThemeMode _load(SharedPreferences prefs) {
    final String? saved = prefs.getString(_storageKey);
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == saved,
      orElse: () => ThemeMode.system,
    );
  }
}
