import 'package:farol/domain/user_preferences.dart';
import 'package:farol/domain/topics.dart';
import 'package:farol/core/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('round-trips through JSON', () {
    final preferences = UserPreferences.defaults().copyWith(
      topics: {'Mundo', 'Ciência'},
      mutedSourceIds: {'viral'},
      speechRate: 1.5,
      themeMode: ThemeMode.dark,
      languageCode: 'fr',
      voiceName: 'Samantha',
      voiceLocale: 'en-GB',
      useFahrenheit: true,
    );

    final decoded = UserPreferences.fromJson(preferences.toJson());

    expect(decoded.topics, preferences.topics);
    expect(decoded.mutedSourceIds, preferences.mutedSourceIds);
    expect(decoded.speechRate, preferences.speechRate);
    expect(decoded.themeMode, preferences.themeMode);
    expect(decoded.languageCode, 'fr');
    expect(decoded.voiceName, 'Samantha');
    expect(decoded.voiceLocale, 'en-GB');
    expect(decoded.useFahrenheit, isTrue);
  });

  test('falls back to defaults for malformed data', () {
    final decoded = UserPreferences.fromJson({'themeMode': 'unknown'});
    final defaults = UserPreferences.defaults();

    expect(decoded.themeMode, defaults.themeMode);
    expect(decoded.speechRate, defaults.speechRate);
    expect(decoded.topics, defaults.topics);
  });

  test('migrates the old speed scale and full default topic set', () {
    final decoded = UserPreferences.fromJson({
      'speechRate': 0.4,
      'topics': legacyDefaultTopics.toList(),
    });
    expect(decoded.speechRate, 0.75);
    expect(decoded.topics, containsAll(canonicalTopics));
    expect(decoded.topics.length, canonicalTopics.length);
  });

  test('keeps a customised topic selection while migrating speed', () {
    final decoded = UserPreferences.fromJson({
      'speechRate': 0.5,
      'topics': ['Mundo'],
    });
    expect(decoded.speechRate, 1.0);
    expect(decoded.topics, {'Mundo'});
  });
}
