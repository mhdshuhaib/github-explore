import 'package:flutter/material.dart';

import '../../core/storage/local_storage_service.dart';

/// Persists the user's light / dark / system preference.
class ThemeProvider extends ChangeNotifier {
  ThemeProvider(this._storage);

  final LocalStorageService _storage;

  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  Future<void> load() async {
    final String? stored = await _storage.readString(StorageKeys.themeMode);
    final ThemeMode? restored = switch (stored) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => null,
    };
    if (restored == null || restored == _themeMode) return;

    _themeMode = restored;
    notifyListeners();
  }

  /// Flips between light and dark. When following the system, the first tap
  /// moves to the opposite of what's currently on screen.
  Future<void> toggle(Brightness currentBrightness) async {
    final ThemeMode next = switch (_themeMode) {
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.light,
      ThemeMode.system =>
        currentBrightness == Brightness.dark
            ? ThemeMode.light
            : ThemeMode.dark,
    };
    await setThemeMode(next);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == _themeMode) return;
    _themeMode = mode;
    notifyListeners();
    await _storage.writeString(StorageKeys.themeMode, mode.name);
  }
}
