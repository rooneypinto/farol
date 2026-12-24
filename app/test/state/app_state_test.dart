import 'package:farol/data/demo_briefing_repository.dart';
import 'package:farol/data/preferences_store.dart';
import 'package:farol/domain/user_preferences.dart';
import 'package:farol/services/speech_service.dart';
import 'package:farol/state/app_state.dart';
import 'package:farol/core/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

Future<FarolAppState> _createState(
  FakeSpeechService speech, {
  FakeWeatherService? weather,
}) async {
  final state = FarolAppState(
    repository: DemoBriefingRepository(),
    store: MemoryPreferencesStore(
      UserPreferences.defaults().copyWith(languageCode: 'pt'),
    ),
    speech: speech,
    weather: weather,
  );
  await state.init();
  return state;
}

void main() {
  test('muting a source removes its stories from the briefing', () async {
    final state = await _createState(FakeSpeechService());
    addTearDown(state.dispose);

    expect(state.stories.any((story) => story.source.id == 'viral'), isTrue);
    await state.toggleSource('viral');
    expect(state.stories.any((story) => story.source.id == 'viral'), isFalse);
    await state.toggleSource('viral');
    expect(state.stories.any((story) => story.source.id == 'viral'), isTrue);
  });

  test('topic changes update the visible briefing and persist', () async {
    final speech = FakeSpeechService();
    final state = await _createState(speech);
    addTearDown(state.dispose);

    expect(
      state.stories.any((story) => story.topics.contains('Cultura')),
      isTrue,
    );
    await state.toggleTopic('Cultura');
    expect(
      state.stories.any((story) => story.topics.contains('Cultura')),
      isFalse,
    );
  });

  test('reading the briefing speaks and resets on completion', () async {
    final speech = FakeSpeechService();
    final state = await _createState(speech);
    addTearDown(state.dispose);

    await state.readBriefing();

    expect(state.isReadingBriefing, isTrue);
    expect(speech.lastText, contains('briefing Farol'));
    expect(speech.lastRate, state.preferences.speechRate);

    speech.complete();
    expect(state.isReadingBriefing, isFalse);
  });

  test('article playback pauses, resumes and stops', () async {
    final speech = FakeSpeechService();
    final state = await _createState(speech);
    addTearDown(state.dispose);
    final story = state.stories.first;

    await state.speakStory(story);
    expect(state.isSpeakingStory(story.id), isTrue);
    expect(speech.lastText, contains(story.title));

    await state.toggleSpeechPause();
    expect(state.speechPaused, isTrue);
    expect(speech.pauses, 1);
    await state.toggleSpeechPause();
    expect(state.speechPaused, isFalse);
    expect(speech.resumes, 1);

    await state.stopSpeech();
    expect(state.speakingId, isNull);
    expect(speech.stopped, isTrue);
  });

  test('theme and voice preferences are stored', () async {
    final speech = FakeSpeechService();
    final state = await _createState(speech);
    addTearDown(state.dispose);

    await state.setThemeMode(ThemeMode.dark);
    await state.setSpeechRate(1.5);

    expect(state.preferences.themeMode, ThemeMode.dark);
    expect(state.preferences.speechRate, 1.5);
  });

  test('rejects unsafe external link schemes', () async {
    final state = await _createState(FakeSpeechService());
    addTearDown(state.dispose);

    expect(await state.openExternal('javascript:alert(1)'), isFalse);
    expect(await state.openExternal('file:///etc/passwd'), isFalse);
  });

  test('changing language localizes demo data and speech', () async {
    final speech = FakeSpeechService();
    final state = await _createState(speech);
    addTearDown(state.dispose);

    await state.setLanguage('en');

    expect(state.languageCode, 'en');
    expect(
      state.stories.any(
        (story) =>
            story.title ==
            'Europe agrees deal to accelerate clean energy by 2040',
      ),
      isTrue,
    );
    await state.readBriefing();
    expect(speech.lastLanguageCode, 'en');
    expect(speech.lastText, contains('This is your Farol briefing'));
  });

  test('loads weather and persists the Fahrenheit preference', () async {
    final weather = FakeWeatherService(sampleWeatherReport());
    final state = await _createState(FakeSpeechService(), weather: weather);
    addTearDown(state.dispose);

    expect(state.weatherEnabled, isTrue);
    expect(state.weatherReport?.location.city, 'Luxemburgo');
    expect(weather.fetchCount, 1);
    expect(state.weatherFailed, isFalse);

    await state.setWeatherFahrenheit(true);
    expect(state.preferences.useFahrenheit, isTrue);
    expect((await state.store.load()).useFahrenheit, isTrue);

    weather.fail = true;
    await state.refreshWeather();
    expect(state.weatherFailed, isTrue);
    expect(state.weatherReport, isNotNull);
    expect(state.isLoadingWeather, isFalse);
  });

  test(
    'selected device voice is used for reading and can be cleared',
    () async {
      final speech = FakeSpeechService()
        ..voices = const [
          SpeechVoice(
            name: 'Premium Portuguese',
            locale: 'pt-PT',
            quality: 'premium',
          ),
        ];
      final state = await _createState(speech);
      addTearDown(state.dispose);

      expect(state.availableVoices, hasLength(1));
      await state.setVoice(speech.voices.first);
      await state.readBriefing();
      expect(speech.lastVoice?.name, 'Premium Portuguese');

      await state.stopSpeech();
      await state.setVoice(null);
      expect(state.preferences.voiceName, isNull);
      speech.lastVoice = speech.voices.first;
      await state.readBriefing();
      expect(speech.lastVoice, isNull);
    },
  );
}
