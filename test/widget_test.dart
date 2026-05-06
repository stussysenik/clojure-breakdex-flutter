import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cljd_clojuredart/breakdex/domain.dart';
import 'package:cljd_clojuredart/breakdex/export.dart';
import 'package:cljd_clojuredart/breakdex/persistence.dart';
import 'package:cljd_clojuredart/main.dart' as app;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  String? clipboardText;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    clipboardText = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      switch (call.method) {
        case 'Clipboard.setData':
          clipboardText = (call.arguments as Map?)?['text'] as String?;
          return null;
        case 'Clipboard.getData':
          return <String, Object?>{'text': clipboardText};
        default:
          return null;
      }
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  testWidgets('app entrypoint renders the Breakdex shell', (
    WidgetTester tester,
  ) async {
    app.main();
    await tester.pumpAndSettle();

    expect(find.text('Moves'), findsWidgets);
    expect(find.text('Drill'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('Lab'), findsOneWidget);
    expect(find.text('Flow'), findsOneWidget);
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
      combos: const [],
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
          videoPath: 'assets/fixtures-red-beat.mp4',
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
    final startButton = find.byKey(const Key('start-drill-session'));
    await tester.scrollUntilVisible(startButton, 160);
    tester.widget<FilledButton>(startButton).onPressed!.call();
    await tester.pumpAndSettle();
    final easyButton = find.widgetWithText(FilledButton, 'Easy');
    tester.widget<FilledButton>(easyButton).onPressed!.call();
    await tester.pumpAndSettle();

    expect(find.text('100%'), findsOneWidget);
  });

  testWidgets('arsenal add flow shows the new move', (
    WidgetTester tester,
  ) async {
    app.main();
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Add Move'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'Halo');
    await tester.enterText(find.byType(TextField).at(1), 'Power');
    await tester.enterText(
      find.byType(TextField).at(2),
      'Keep the shoulders stacked while the legs stay wide.',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save Move'));
    await tester.pumpAndSettle();

    expect(find.text('Halo'), findsWidgets);
  });

  testWidgets('combo editor saves a combo and persists it', (
    WidgetTester tester,
  ) async {
    app.main();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('segment-combos')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('add-combo-button')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('combo-name-field')),
      'Power String',
    );
    await tester.enterText(
      find.byKey(const Key('combo-notes-field')),
      'Thread the power set from entry to landing.',
    );
    await tester.tap(find.byKey(const Key('combo-pick-toprock-step-over')));
    await tester.pumpAndSettle();
    final sheetScrollable = find.byType(Scrollable).last;
    final windmillPicker = find.byKey(const Key('combo-pick-windmill'));
    await tester.scrollUntilVisible(
      windmillPicker,
      160,
      scrollable: sheetScrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(windmillPicker);
    await tester.pumpAndSettle();
    final saveComboButton = find.byKey(const Key('save-combo-button'));
    await tester.scrollUntilVisible(
      saveComboButton,
      160,
      scrollable: sheetScrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(saveComboButton, warnIfMissed: false);
    await tester.pumpAndSettle();

    final preferences = await SharedPreferences.getInstance();
    final snapshot = preferences.getString(breakdexStorageKey);
    final persisted = snapshot == null
        ? null
        : appStateFromSnapshot(jsonDecode(snapshot));
    final combo = persisted?.combos
        .where((entry) => entry.name == 'Power String')
        .toList();

    expect(combo, isNotNull);
    expect(combo, isNotEmpty);
    expect(combo?.single.moveIds, ['toprock-step-over', 'windmill']);

    final comboRow = find.textContaining('Power String');
    await tester.scrollUntilVisible(
      comboRow,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(comboRow, findsOneWidget);
  });

  testWidgets('combos segment shows persisted combo entries', (
    WidgetTester tester,
  ) async {
    app.main();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('segment-combos')));
    await tester.pumpAndSettle();

    final comboRow = find.textContaining('Step Over -> Six-Step');
    await tester.scrollUntilVisible(
      comboRow,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(comboRow);
    await tester.pumpAndSettle();

    expect(find.text('Combo'), findsOneWidget);
    expect(find.textContaining('Step Over -> Six-Step'), findsOneWidget);
    expect(find.text('Sequence'), findsOneWidget);
    expect(find.text('Six-Step'), findsWidgets);
    expect(find.text('Add Move'), findsNothing);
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

  testWidgets('seeded move detail renders the video surface', (
    WidgetTester tester,
  ) async {
    app.main();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Baby Freeze').first);
    await tester.pumpAndSettle();

    expect(find.text('Video'), findsOneWidget);
    expect(find.byKey(const Key('move-detail-video')), findsOneWidget);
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
      combos: const [],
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

    await tester.tap(find.byIcon(Icons.settings_outlined).first);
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

    final backButton = find.byIcon(Icons.chevron_left);
    while (backButton.evaluate().isEmpty) {
      await tester.drag(find.byType(ListView).first, const Offset(0, 240));
      await tester.pumpAndSettle();
    }
    await tester.tap(backButton);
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

  testWidgets('settings export copies a round-trippable backup', (
    WidgetTester tester,
  ) async {
    app.main();
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.settings_outlined).first);
    await tester.pumpAndSettle();

    final exportButton = find.byKey(const Key('export-backup'));
    await tester.scrollUntilVisible(
      exportButton,
      160,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(exportButton);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Copy JSON'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    final clipboard = await Clipboard.getData('text/plain');
    final restored = clipboard == null || clipboard.text == null
        ? null
        : appStateFromBreakdexExport(clipboard.text!);

    expect(restored, isNotNull);
    expect(restored?.moves, isNotEmpty);
    expect(restored?.combos, isNotEmpty);
  });

  testWidgets('settings appearance choices persist to local state', (
    WidgetTester tester,
  ) async {
    app.main();
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.settings_outlined).first);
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
    final accentTile = find.text('Accent Color').first;
    await tester.ensureVisible(accentTile);
    await tester.pumpAndSettle();
    await tester.tap(accentTile);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '#FF198038');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply'));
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
