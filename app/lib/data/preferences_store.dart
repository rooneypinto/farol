import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/user_preferences.dart';

/// Persistence boundary so tests can use an in-memory implementation.
abstract interface class PreferencesStore {
  Future<UserPreferences> load();
  Future<void> save(UserPreferences preferences);
}

class SharedPreferencesStore implements PreferencesStore {
  static const _key = 'farol.preferences.v1';

  @override
  Future<UserPreferences> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return UserPreferences.defaults();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return UserPreferences.defaults();
      }
      return UserPreferences.fromJson(decoded);
    } on FormatException {
      return UserPreferences.defaults();
    }
  }

  @override
  Future<void> save(UserPreferences preferences) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(preferences.toJson()));
  }
}

/// In-memory store for tests and previews.
class MemoryPreferencesStore implements PreferencesStore {
  MemoryPreferencesStore([UserPreferences? initial])
    : _preferences = initial ?? UserPreferences.defaults();

  UserPreferences _preferences;

  @override
  Future<UserPreferences> load() async => _preferences;

  @override
  Future<void> save(UserPreferences preferences) async {
    _preferences = preferences;
  }
}
