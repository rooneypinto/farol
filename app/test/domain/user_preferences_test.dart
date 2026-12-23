import 'package:farol/domain/user_preferences.dart';
import 'package:farol/core/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('round-trips through JSON', () {
    final preferences = UserPreferences.defaults().copyWith(
      topics: {'Mundo', 'Ciência'},
      mutedSourceIds: {'viral'},
      speechRate: 0.6,
      themeMode: ThemeMode.dark,
      languageCode: 'fr',
    );

    final decoded = UserPreferences.fromJson(preferences.toJson());

    expect(decoded.topics, preferences.topics);
    expect(decoded.mutedSourceIds, preferences.mutedSourceIds);
    expect(decoded.speechRate, preferences.speechRate);
    expect(decoded.themeMode, preferences.themeMode);
    expect(decoded.languageCode, 'fr');
  });

  test('falls back to defaults for malformed data', () {
    final decoded = UserPreferences.fromJson({'themeMode': 'unknown'});
    final defaults = UserPreferences.defaults();

    expect(decoded.themeMode, defaults.themeMode);
    expect(decoded.speechRate, defaults.speechRate);
    expect(decoded.topics, defaults.topics);
  });
}
