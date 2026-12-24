import 'dart:convert';

import 'package:farol/app.dart';
import 'package:farol/core/material.dart';
import 'package:farol/data/api_briefing_repository.dart';
import 'package:farol/data/demo_briefing_repository.dart';
import 'package:farol/data/preferences_store.dart';
import 'package:farol/domain/user_preferences.dart';
import 'package:farol/services/speech_service.dart';
import 'package:farol/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'support/fakes.dart';

MemoryPreferencesStore _ptStore() => MemoryPreferencesStore(
  UserPreferences.defaults().copyWith(languageCode: 'pt'),
);

void main() {
  testWidgets('opens the daily briefing, shows provenance and reads aloud', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1290, 2796);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final speech = FakeSpeechService();
    final state = FarolAppState(
      repository: DemoBriefingRepository(),
      store: _ptStore(),
      speech: speech,
    );

    await tester.pumpWidget(FarolApp(state: state));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.text('Em destaque'), findsOneWidget);
    expect(find.text('BRIEFING DIÁRIO'), findsOneWidget);
    expect(find.textContaining('Jornal do Atlântico - Portugal'), findsWidgets);

    final firstTitle = state.stories.first.title;
    await tester.ensureVisible(find.text(firstTitle));
    await tester.tap(find.text(firstTitle));
    await tester.pumpAndSettle();

    expect(find.text('Confiança explicada'), findsOneWidget);
    expect(find.text('Ler na fonte original'), findsOneWidget);
    expect(find.text('Ouvir'), findsOneWidget);

    await tester.tap(find.text('Ouvir'));
    await tester.pump();

    expect(speech.lastText, contains(firstTitle));
    expect(state.isSpeakingStory(state.stories.first.id), isTrue);
  });

  testWidgets(
    'desktop layout shows the feed and the selected story side by side',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final state = FarolAppState(
        repository: DemoBriefingRepository(),
        store: _ptStore(),
        speech: FakeSpeechService(),
      );

      await tester.pumpWidget(FarolApp(state: state));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      expect(find.text('Em destaque'), findsOneWidget);
      expect(find.text('Confiança explicada'), findsOneWidget);

      final secondTitle = state.stories[1].title;
      await tester.ensureVisible(find.text(secondTitle));
      await tester.tap(find.text(secondTitle));
      await tester.pumpAndSettle();

      expect(find.text(secondTitle), findsNWidgets(2));
    },
  );

  testWidgets('briefing playback exposes pause and stop controls', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1290, 2796);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final speech = FakeSpeechService();
    final state = FarolAppState(
      repository: DemoBriefingRepository(),
      store: _ptStore(),
      speech: speech,
    );

    await tester.pumpWidget(FarolApp(state: state));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ouvir briefing'));
    await tester.pump();

    expect(state.isReadingBriefing, isTrue);
    expect(find.text('Pausa'), findsOneWidget);
    expect(find.text('Parar'), findsOneWidget);

    await tester.tap(find.text('Pausa'));
    await tester.pump();
    expect(state.speechPaused, isTrue);
    expect(find.text('Retomar'), findsOneWidget);

    await tester.tap(find.text('Parar'));
    await tester.pump();
    expect(state.isReadingBriefing, isFalse);
    expect(find.text('Ouvir briefing'), findsOneWidget);
  });

  testWidgets('preferences screen updates topic selection', (tester) async {
    tester.view.physicalSize = const Size(1290, 2796);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = FarolAppState(
      repository: DemoBriefingRepository(),
      store: _ptStore(),
      speech: FakeSpeechService(),
    );

    await tester.pumpWidget(FarolApp(state: state));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Preferências'));
    await tester.pumpAndSettle();

    expect(find.text('Temas'), findsOneWidget);
    expect(find.text('Fontes'), findsOneWidget);

    await tester.ensureVisible(find.text('Tecnologia e Computação'));
    await tester.tap(find.text('Tecnologia e Computação'));
    await tester.pumpAndSettle();

    expect(state.preferences.topics.contains('Tecnologia'), isFalse);
  });

  testWidgets('live API stories hide demo labels and show unassessed risk', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1290, 2796);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final now = DateTime.now().toUtc();
    final payload = {
      'generatedAt': now.toIso8601String(),
      'isDemo': false,
      'stories': [
        {
          'id': 'live-1',
          'title': 'História real de teste',
          'summary': 'Resumo real de teste.',
          'url': 'https://example.org/live-1',
          'source': {
            'id': 'observador',
            'name': 'Observador',
            'domain': 'observador.pt',
            'reputation': null,
          },
          'publishedAt': now
              .subtract(const Duration(hours: 1))
              .toIso8601String(),
          'topics': ['Economia'],
          'readingMinutes': 2,
          'isOpinion': false,
          'verification': {
            'risk': 'unassessed',
            'status': 'unverified',
            'summary': 'Ainda não avaliada.',
            'evidence': [
              {
                'label': 'Fonte identificada',
                'detail': 'Observador (observador.pt)',
                'url': null,
              },
            ],
            'checkedAt': now.toIso8601String(),
            'corroboratingSources': 1,
            'factCheckUrl': null,
          },
        },
      ],
    };
    final state = FarolAppState(
      repository: ApiBriefingRepository(
        baseUrl: 'http://127.0.0.1:8000',
        client: MockClient(
          (_) async => http.Response.bytes(
            utf8.encode(jsonEncode(payload)),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          ),
        ),
      ),
      store: _ptStore(),
      speech: FakeSpeechService(),
    );

    await tester.pumpWidget(FarolApp(state: state));
    await tester.pumpAndSettle();

    expect(find.text('DEMO'), findsNothing);
    expect(find.text('História real de teste'), findsOneWidget);
    expect(find.text('Não avaliado'), findsOneWidget);
    expect(state.isDemoMode, isFalse);
  });

  testWidgets('preferences language chips switch the whole interface', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1290, 2796);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = FarolAppState(
      repository: DemoBriefingRepository(),
      store: _ptStore(),
      speech: FakeSpeechService(),
    );

    await tester.pumpWidget(FarolApp(state: state));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Preferências'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Français'));
    await tester.tap(find.text('Français'));
    await tester.pumpAndSettle();

    expect(state.languageCode, 'fr');
    expect(state.preferences.languageCode, 'fr');
    expect(find.text('Un briefing\nà votre mesure.'), findsOneWidget);
    expect(find.text('Préférences'), findsOneWidget);
  });

  testWidgets(
    'home language menu switches language without opening preferences',
    (tester) async {
      tester.view.physicalSize = const Size(1290, 2796);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final state = FarolAppState(
        repository: DemoBriefingRepository(),
        store: _ptStore(),
        speech: FakeSpeechService(),
      );

      await tester.pumpWidget(FarolApp(state: state));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Português'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Français'));
      await tester.pumpAndSettle();

      expect(state.languageCode, 'fr');
      expect(state.preferences.languageCode, 'fr');
      expect(find.text('Français'), findsOneWidget);
      expect(
        state.stories.any((story) => story.title.contains("L'Europe")),
        isTrue,
      );
    },
  );

  testWidgets('article audio dock opens the voice and speed picker', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1290, 2796);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final speech = FakeSpeechService()
      ..voices = const [
        SpeechVoice(name: 'Voz de teste', locale: 'pt-PT', quality: 'premium'),
      ];
    final state = FarolAppState(
      repository: DemoBriefingRepository(),
      store: _ptStore(),
      speech: speech,
    );

    await tester.pumpWidget(FarolApp(state: state));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    await tester.tap(find.text(state.stories.first.title));
    await tester.pumpAndSettle();

    expect(find.text('Voz e velocidade · 1,00×'), findsOneWidget);
    await tester.tap(find.text('Voz e velocidade · 1,00×'));
    await tester.pumpAndSettle();

    expect(find.text('Voz e velocidade'), findsOneWidget);
    expect(find.text('Velocidade da voz'), findsOneWidget);

    await tester.tap(find.text('1,25×'));
    await tester.pumpAndSettle();
    expect(state.preferences.speechRate, 1.25);

    await tester.tap(find.text('Automática (melhor voz local)'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Voz de teste'));
    await tester.pumpAndSettle();
    expect(state.preferences.voiceName, 'Voz de teste');

    await tester.tap(find.text('Fechar'));
    await tester.pumpAndSettle();
    expect(find.text('Fechar'), findsNothing);
    expect(find.text('Voz e velocidade · 1,25×'), findsOneWidget);
  });

  testWidgets('sidebar weather card opens the full weather sheet', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final weather = FakeWeatherService(sampleWeatherReport());
    final state = FarolAppState(
      repository: DemoBriefingRepository(),
      store: _ptStore(),
      speech: FakeSpeechService(),
      weather: weather,
    );

    await tester.pumpWidget(FarolApp(state: state));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.text('Luxemburgo'), findsOneWidget);
    expect(find.text('18°C'), findsOneWidget);
    expect(find.text('Ver previsão completa'), findsOneWidget);
    expect(find.text('METEOROLOGIA'), findsOneWidget);

    await tester.tap(find.text('Ver previsão completa'));
    await tester.pumpAndSettle();

    expect(find.text('Detalhes de agora'), findsOneWidget);
    expect(find.text('Barómetro'), findsOneWidget);
    expect(find.text('Qualidade do ar'), findsOneWidget);
    expect(find.text('Pólen'), findsOneWidget);
    expect(find.text('Risco de incêndio'), findsOneWidget);
    expect(find.text('Riscos e eventos'), findsOneWidget);
    expect(find.text('Trovoadas e tornado'), findsOneWidget);

    await tester.tap(find.text('°F'));
    await tester.pumpAndSettle();
    expect(state.preferences.useFahrenheit, isTrue);
    expect(find.text('65°F'), findsWidgets);

    await tester.ensureVisible(find.text('Fechar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fechar'));
    await tester.pumpAndSettle();
    expect(find.text('Detalhes de agora'), findsNothing);
    expect(find.text('65°F'), findsOneWidget);
  });
}
