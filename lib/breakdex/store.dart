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
    _setState(addMove(value, name, category, notes));
  }

  void editMoveEntry({
    required String moveId,
    required String name,
    String category = '',
    String notes = '',
  }) {
    _setState(editMove(value, moveId, name, category, notes));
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

  void saveComboEntry({
    String? comboId,
    required String name,
    String notes = '',
    required List<String> moveIds,
  }) {
    _setState(
      saveCombo(
        value,
        comboId: comboId,
        name: name,
        notes: notes,
        moveIds: moveIds,
      ),
    );
  }

  void deleteComboEntry(String comboId) {
    _setState(deleteCombo(value, comboId));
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

  void setCustomAccentColorValue(int colorValue) {
    _setState(setAccentColorValue(value, colorValue));
  }

  void resetCustomAccentColorValue() {
    _setState(resetAccentColorValue(value));
  }

  void setMoveLevelColorOverrideValue(MoveLevel level, int colorValue) {
    _setState(setMoveLevelColorValue(value, level, colorValue));
  }

  void resetMoveLevelColorOverrides() {
    _setState(resetMoveLevelColorValues(value));
  }

  void setRatingColorOverrideValue(ReviewRating rating, int colorValue) {
    _setState(setRatingColorValue(value, rating, colorValue));
  }

  void resetRatingColorOverrides() {
    _setState(resetRatingColorValues(value));
  }

  void resetToSeed() {
    _setState(seedState());
  }

  void _setState(AppState nextState) {
    value = nextState;
    final persistState = _persistState;
    if (persistState != null) {
      unawaited(
        persistState(nextState).catchError((Object error, StackTrace stack) {
          FlutterError.reportError(
            FlutterErrorDetails(
              exception: error,
              stack: stack,
              library: 'breakdex.store',
              context: ErrorDescription('while persisting app state'),
            ),
          );
        }),
      );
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
