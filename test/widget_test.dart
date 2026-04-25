import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cljd_clojuredart/breakdex/domain.dart';
import 'package:cljd_clojuredart/breakdex/persistence.dart';
import 'package:cljd_clojuredart/main.dart' as app;

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('app entrypoint renders the Breakdex shell', (
    WidgetTester tester,
  ) async {
    app.main();
    await tester.pumpAndSettle();

    expect(find.text('Arsenal'), findsWidgets);
    expect(find.text('Drill'), findsOneWidget);
    expect(find.text('Flow'), findsOneWidget);
    expect(find.text('Stats'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Baby Freeze'), findsOneWidget);
    expect(find.text('Add Move'), findsOneWidget);
  });

  testWidgets('app hydrates from persisted state before showing the shell', (
    WidgetTester tester,
  ) async {
    final persisted = AppState(
      query: '',
      appearance: const AppearancePreferences(
        themeSetting: ThemeSetting.dark,
        viewingMode: ViewingMode.monoOutline,
        fontFamily: AppFontFamily.spaceMono,
        accentPreset: AccentPreset.gold,
      ),
      reviewSession: const ReviewSession(good: 2),
      moves: [
        MoveEntry(
          id: '1990',
          name: '1990',
          category: 'Power',
          notes: 'Stay stacked over the hands.',
          level: MoveLevel.review,
          focusScore: 1,
          createdAt: DateTime(2026, 4, 1),
          lastTrainedAt: DateTime(2026, 4, 24),
          comboHints: const ['Swipe'],
        ),
      ],
    );
    SharedPreferences.setMockInitialValues({
      breakdexStorageKey: encodeAppState(persisted),
    });

    app.main();
    await tester.pumpAndSettle();

    expect(find.text('1990'), findsOneWidget);
    expect(find.text('Baby Freeze'), findsNothing);
  });

  testWidgets('drill screen records a rating', (WidgetTester tester) async {
    app.main();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Drill'));
    await tester.pumpAndSettle();
    final easyButton = find.widgetWithText(FilledButton, 'Easy');
    await tester.scrollUntilVisible(easyButton, 120);
    await tester.tap(easyButton, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.text('100%'), findsOneWidget);
  });

  testWidgets('move detail can edit a move and persist the update', (
    WidgetTester tester,
  ) async {
    app.main();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Baby Freeze').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit move'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'Chair Freeze');
    await tester.enterText(find.byType(TextField).at(1), 'Freeze');
    await tester.enterText(
      find.byType(TextField).at(2),
      'Drive the knee into the shelf before lifting.',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save Changes'));
    await tester.pumpAndSettle();

    expect(find.text('Chair Freeze'), findsWidgets);

    final preferences = await SharedPreferences.getInstance();
    final snapshot = preferences.getString(breakdexStorageKey);
    final persisted = snapshot == null
        ? null
        : appStateFromSnapshot(jsonDecode(snapshot));
    expect(persisted, isNotNull);
    expect(persisted?.moves.any((move) => move.name == 'Chair Freeze'), isTrue);
    expect(persisted?.moves.any((move) => move.name == 'Baby Freeze'), isFalse);
  });

  testWidgets('move detail can delete a move and persist removal', (
    WidgetTester tester,
  ) async {
    app.main();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Baby Freeze').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete move'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Baby Freeze'), findsNothing);

    final preferences = await SharedPreferences.getInstance();
    final snapshot = preferences.getString(breakdexStorageKey);
    final persisted = snapshot == null
        ? null
        : appStateFromSnapshot(jsonDecode(snapshot));
    expect(persisted, isNotNull);
    expect(persisted?.moves.any((move) => move.name == 'Baby Freeze'), isFalse);
  });

  testWidgets('settings reset restores seeded data and persists it', (
    WidgetTester tester,
  ) async {
    final persisted = AppState(
      query: '',
      appearance: AppearancePreferences.defaults,
      reviewSession: const ReviewSession(easy: 1),
      moves: [
        MoveEntry(
          id: 'airflare',
          name: 'Airflare',
          category: 'Power',
          notes: 'Commit through the shoulder line.',
          level: MoveLevel.learning,
          focusScore: 2,
          createdAt: DateTime(2026, 4, 10),
          lastTrainedAt: DateTime(2026, 4, 24),
          comboHints: const ['Windmill'],
        ),
      ],
    );
    SharedPreferences.setMockInitialValues({
      breakdexStorageKey: encodeAppState(persisted),
    });

    app.main();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    final resetButton = find.byKey(const Key('reset-local-data'));
    while (resetButton.evaluate().isEmpty) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -240));
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(resetButton);
    await tester.pumpAndSettle();
    await tester.tap(resetButton);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Reset').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Arsenal'));
    await tester.pumpAndSettle();

    expect(find.text('Baby Freeze'), findsOneWidget);
    expect(find.text('Airflare'), findsNothing);

    final preferences = await SharedPreferences.getInstance();
    final snapshot = preferences.getString(breakdexStorageKey);
    final restored = snapshot == null
        ? null
        : appStateFromSnapshot(jsonDecode(snapshot));
    expect(restored, isNotNull);
    expect(restored?.moves.any((move) => move.name == 'Baby Freeze'), isTrue);
    expect(restored?.moves.any((move) => move.name == 'Airflare'), isFalse);
  });

  testWidgets('settings appearance choices persist to local state', (
    WidgetTester tester,
  ) async {
    app.main();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Marker'));
    await tester.pumpAndSettle();
    final spaceMonoChip = find.widgetWithText(ChoiceChip, 'Space Mono');
    await tester.ensureVisible(spaceMonoChip);
    await tester.pumpAndSettle();
    await tester.tap(spaceMonoChip);
    await tester.pumpAndSettle();
    final greenAccent = find.byKey(const Key('accent-emerald'));
    await tester.ensureVisible(greenAccent);
    await tester.pumpAndSettle();
    await tester.tap(greenAccent);
    await tester.pumpAndSettle();

    final preferences = await SharedPreferences.getInstance();
    final snapshot = preferences.getString(breakdexStorageKey);
    final persisted = snapshot == null
        ? null
        : appStateFromSnapshot(jsonDecode(snapshot));

    expect(persisted, isNotNull);
    expect(persisted?.appearance.themeSetting, ThemeSetting.dark);
    expect(persisted?.appearance.viewingMode, ViewingMode.monoOutline);
    expect(persisted?.appearance.fontFamily, AppFontFamily.spaceMono);
    expect(persisted?.appearance.accentPreset, AccentPreset.emerald);
  });
}
