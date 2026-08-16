import 'package:shared_preferences/shared_preferences.dart';

/// Thin abstraction over the device key-value store.
///
/// Declaring an interface keeps `SharedPreferences` out of repositories (and
/// well away from the UI), and lets tests swap in an in-memory double without
/// binary-messenger plumbing.
abstract interface class LocalStorageService {
  Future<String?> readString(String key);
  Future<void> writeString(String key, String value);
  Future<void> remove(String key);
}

class SharedPreferencesStorageService implements LocalStorageService {
  /// [preferences] can be supplied in tests to avoid touching the platform
  /// channel; production code lets it resolve lazily on first use.
  SharedPreferencesStorageService([this._preferences]);

  SharedPreferences? _preferences;

  Future<SharedPreferences> get _instance async =>
      _preferences ??= await SharedPreferences.getInstance();

  @override
  Future<String?> readString(String key) async =>
      (await _instance).getString(key);

  @override
  Future<void> writeString(String key, String value) async =>
      (await _instance).setString(key, value);

  @override
  Future<void> remove(String key) async => (await _instance).remove(key);
}

/// Keys owned by the app. Centralized so they cannot drift or collide.
abstract final class StorageKeys {
  const StorageKeys._();

  static const String recentSearches = 'recent_searches_v1';
  static const String themeMode = 'theme_mode_v1';
}
