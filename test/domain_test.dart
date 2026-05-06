import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cljd_clojuredart/breakdex/domain.dart';
import 'package:cljd_clojuredart/breakdex/theme.dart';

void main() {
  test('search selector filters moves by query', () {
    final state = setQuery(seedState(), 'wind');

    expect(visibleMoves(state).map((move) => move.name), ['Windmill']);
  });

  test('rating the current move updates session and queue', () {
    final initial = seedState();
    final current = currentReviewMove(initial);
    final updated = rateCurrentMove(initial, ReviewRating.easy);

    expect(current?.name, 'Baby Freeze');
    expect(updated.reviewSession.easy, 1);
    expect(dueMoves(updated).any((move) => move.id == current?.id), isFalse);
  });

  test('editing a move updates its saved details', () {
    final initial = seedState();
    final move = initial.moves.firstWhere((entry) => entry.id == 'baby-freeze');
    final updated = editMove(
      initial,
      move.id,
      'Chair Freeze',
      'Freeze',
      'Drive the knee into the shelf before lifting.',
    );
    final edited = updated.moves.firstWhere((entry) => entry.id == move.id);

    expect(edited.name, 'Chair Freeze');
    expect(edited.category, 'Freeze');
    expect(edited.notes, 'Drive the knee into the shelf before lifting.');
    expect(edited.level, move.level);
  });

  test('deleting a move removes it from the library and due queue', () {
    final initial = seedState();
    final current = currentReviewMove(initial);
    final updated = deleteMove(initial, current!.id);

    expect(updated.moves.length, initial.moves.length - 1);
    expect(updated.moves.any((move) => move.id == current.id), isFalse);
    expect(dueMoves(updated).any((move) => move.id == current.id), isFalse);
  });

  test('seed state derives persisted combos from move hints', () {
    final state = seedState();
    final combo = visibleCombos(
      state,
    ).firstWhere((entry) => entry.name == 'Step Over -> Six-Step');
    final steps = comboStepMoves(state, combo);

    expect(state.combos, isNotEmpty);
    expect(state.moves.where((entry) => entry.videoPath != null), isNotEmpty);
    expect(combo.moveIds.length, 2);
    expect(steps.map((move) => move.name), ['Step Over', 'Six-Step']);
  });

  test('app state encodes and decodes as a stable snapshot', () {
    final seeded = seedState();
    final updated = addMove(
      setAccentPreset(
        setFontFamily(
          setViewingMode(
            setThemeSetting(setQuery(seeded, 'freeze'), ThemeSetting.dark),
            ViewingMode.monoOutline,
          ),
          AppFontFamily.spaceMono,
        ),
        AccentPreset.gold,
      ),
      'Halo',
      'Power',
      'Keep the shoulders wide.',
    );

    final decoded = appStateFromEncoded(encodeAppState(updated));

    expect(decoded, isNotNull);
    expect(decoded?.appearance.themeSetting, ThemeSetting.dark);
    expect(decoded?.appearance.viewingMode, ViewingMode.monoOutline);
    expect(decoded?.appearance.fontFamily, AppFontFamily.spaceMono);
    expect(decoded?.appearance.accentPreset, AccentPreset.gold);
    expect(decoded?.query, isEmpty);
    expect(decoded?.moves.first.name, 'Halo');
    expect(
      decoded?.moves.firstWhere((move) => move.id == 'baby-freeze').videoPath,
      'assets/fixtures-blue-beat.mp4',
    );
    expect(decoded?.combos, isNotEmpty);
    expect(decoded?.reviewSession.total, updated.reviewSession.total);
  });

  test('legacy dark-mode snapshots migrate into appearance preferences', () {
    final migrated = appStateFromSnapshot({
      'moves': appStateToSnapshot(seedState())['moves'],
      'query': '',
      'darkMode': true,
      'reviewSession': {'again': 0, 'hard': 0, 'good': 0, 'easy': 0},
    });

    expect(migrated, isNotNull);
    expect(migrated?.appearance.themeSetting, ThemeSetting.dark);
    expect(migrated?.appearance.viewingMode, ViewingMode.standard);
    expect(migrated?.appearance.fontFamily, AppFontFamily.inter);
    expect(migrated?.appearance.accentPreset, AccentPreset.blue);
  });

  test('invalid snapshots fall back to null', () {
    expect(appStateFromEncoded('{"moves":"bad"}'), isNull);
    expect(appStateFromSnapshot({'moves': []}), isNull);
  });

  test('theme adapter follows CLJD-owned appearance decisions', () {
    const appearance = AppearancePreferences(
      themeSetting: ThemeSetting.dark,
      viewingMode: ViewingMode.monoOutline,
      fontFamily: AppFontFamily.spaceMono,
      accentPreset: AccentPreset.gold,
    );

    final theme = buildBreakdexTheme(
      brightness: Brightness.dark,
      appearance: appearance,
    );
    final semantic = theme.extension<BreakdexSemanticTheme>();

    expect(themeModeFor(appearance.themeSetting), ThemeMode.dark);
    expect(theme.colorScheme.primary, BreakdexColors.monoDarkText);
    expect(theme.textTheme.bodyLarge?.fontFamily, isNotNull);
    expect(semantic?.isMonoOutline, isTrue);
    expect(semantic?.stateNew, BreakdexColors.monoDarkText);
  });
}
