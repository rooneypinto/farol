import 'package:farol/app.dart';
import 'package:farol/core/material.dart';
import 'package:farol/data/demo_briefing_repository.dart';
import 'package:farol/data/preferences_store.dart';
import 'package:farol/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes.dart';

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
      store: MemoryPreferencesStore(),
      speech: speech,
    );

    await tester.pumpWidget(FarolApp(state: state));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.text('Em destaque'), findsOneWidget);
    expect(find.text('BRIEFING DIÁRIO'), findsOneWidget);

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
        store: MemoryPreferencesStore(),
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

  testWidgets('preferences screen updates topic selection', (tester) async {
    tester.view.physicalSize = const Size(1290, 2796);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = FarolAppState(
      repository: DemoBriefingRepository(),
      store: MemoryPreferencesStore(),
      speech: FakeSpeechService(),
    );

    await tester.pumpWidget(FarolApp(state: state));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Preferências'));
    await tester.pumpAndSettle();

    expect(find.text('Temas'), findsOneWidget);
    expect(find.text('Fontes'), findsOneWidget);

    await tester.ensureVisible(find.text('Tecnologia'));
    await tester.tap(find.text('Tecnologia'));
    await tester.pumpAndSettle();

    expect(state.preferences.topics.contains('Tecnologia'), isFalse);
  });
}
