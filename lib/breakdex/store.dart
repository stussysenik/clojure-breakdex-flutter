import 'dart:async';

import 'package:flutter/widgets.dart';

import 'domain.dart';

typedef PersistAppState = Future<void> Function(AppState state);

class BreakdexStore extends ValueNotifier<AppState> {
  BreakdexStore({AppState? initialState, PersistAppState? persistState})
    : _persistState = persistState,
      super(initialState ?? seedState());

  final PersistAppState? _persistState;

  void setQueryValue(String query) => _setState(setQuery(value, query));

  void addMoveEntry({
    required String name,
    String category = '',
    String notes = '',
  }) {
    _setState(addMove(value, name: name, category: category, notes: notes));
  }

  void editMoveEntry({
    required String moveId,
    required String name,
    String category = '',
    String notes = '',
  }) {
    _setState(
      editMove(
        value,
        moveId: moveId,
        name: name,
        category: category,
        notes: notes,
      ),
    );
  }

  void deleteMoveEntry(String moveId) {
    _setState(deleteMove(value, moveId));
  }

  void updateMove(String moveId, MoveLevel level) {
    _setState(updateMoveLevel(value, moveId, level));
  }

  void rateMove(ReviewRating rating) {
    _setState(rateCurrentMove(value, rating));
  }

  void setThemeSettingValue(ThemeSetting themeSetting) {
    _setState(setThemeSetting(value, themeSetting));
  }

  void setViewingModeValue(ViewingMode viewingMode) {
    _setState(setViewingMode(value, viewingMode));
  }

  void setFontFamilyValue(AppFontFamily fontFamily) {
    _setState(setFontFamily(value, fontFamily));
  }

  void setAccentPresetValue(AccentPreset accentPreset) {
    _setState(setAccentPreset(value, accentPreset));
  }

  void resetToSeed() {
    _setState(seedState());
  }

  void _setState(AppState nextState) {
    value = nextState;
    final persistState = _persistState;
    if (persistState != null) {
      unawaited(persistState(nextState));
    }
  }
}

class BreakdexScope extends InheritedNotifier<BreakdexStore> {
  const BreakdexScope({
    required BreakdexStore store,
    required super.child,
    super.key,
  }) : super(notifier: store);

  static BreakdexStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<BreakdexScope>();
    assert(scope != null, 'BreakdexScope is missing from the widget tree.');
    return scope!.notifier!;
  }
}
