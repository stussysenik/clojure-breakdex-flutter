import 'package:shared_preferences/shared_preferences.dart';

import 'domain.dart';

const breakdexStorageKey = 'breakdex.app_state';
const themeSettingStorageKey = 'theme_setting';
const viewingModeStorageKey = 'viewing_mode';
const fontFamilyStorageKey = 'font_family';
const accentColorStorageKey = 'accent_color';
const learningStateNewColorStorageKey = 'learning_state_color_new';
const learningStateLearningColorStorageKey = 'learning_state_color_learning';
const learningStateMasteryColorStorageKey = 'learning_state_color_mastery';
const ratingAgainColorStorageKey = 'rating_color_again';
const ratingHardColorStorageKey = 'rating_color_hard';
const ratingGoodColorStorageKey = 'rating_color_good';
const ratingEasyColorStorageKey = 'rating_color_easy';

class BreakdexPersistence {
  const BreakdexPersistence(this._preferences);

  final SharedPreferences _preferences;

  static Future<BreakdexPersistence> open() async {
    final preferences = await SharedPreferences.getInstance();
    return BreakdexPersistence(preferences);
  }

  AppState? load() {
    try {
      final snapshot = _preferences.getString(breakdexStorageKey);
      final storedState = snapshot == null ? null : appStateFromEncoded(snapshot);
      final baseState =
          storedState ?? (_hasStoredAppearancePreferences() ? seedState() : null);
      if (baseState == null) return null;
      return baseState.copyWith(
        appearance: _loadAppearancePreferences(baseState.appearance),
      );
    } on FormatException {
      return _fallbackStateFromAppearancePreferences();
    } on TypeError {
      return _fallbackStateFromAppearancePreferences();
    }
  }

  Future<void> save(AppState state) async {
    await _preferences.setString(breakdexStorageKey, encodeAppState(state));
    final appearance = state.appearance;
    await _preferences.setString(
      themeSettingStorageKey,
      appearance.themeSetting.name,
    );
    await _preferences.setString(
      viewingModeStorageKey,
      appearance.viewingMode.name,
    );
    await _preferences.setString(
      fontFamilyStorageKey,
      appearance.fontFamily.name,
    );
    await _preferences.setInt(
      accentColorStorageKey,
      appearance.accentColorValue,
    );
    await _preferences.setInt(
      learningStateNewColorStorageKey,
      appearance.stateNewColorValue,
    );
    await _preferences.setInt(
      learningStateLearningColorStorageKey,
      appearance.stateLearningColorValue,
    );
    await _preferences.setInt(
      learningStateMasteryColorStorageKey,
      appearance.stateMasteryColorValue,
    );
    await _preferences.setInt(
      ratingAgainColorStorageKey,
      appearance.actionAgainColorValue,
    );
    await _preferences.setInt(
      ratingHardColorStorageKey,
      appearance.actionHardColorValue,
    );
    await _preferences.setInt(
      ratingGoodColorStorageKey,
      appearance.actionGoodColorValue,
    );
    await _preferences.setInt(
      ratingEasyColorStorageKey,
      appearance.actionEasyColorValue,
    );
  }

  bool _hasStoredAppearancePreferences() {
    return _preferences.containsKey(themeSettingStorageKey) ||
        _preferences.containsKey(viewingModeStorageKey) ||
        _preferences.containsKey(fontFamilyStorageKey) ||
        _preferences.containsKey(accentColorStorageKey) ||
        _preferences.containsKey(learningStateNewColorStorageKey) ||
        _preferences.containsKey(learningStateLearningColorStorageKey) ||
        _preferences.containsKey(learningStateMasteryColorStorageKey) ||
        _preferences.containsKey(ratingAgainColorStorageKey) ||
        _preferences.containsKey(ratingHardColorStorageKey) ||
        _preferences.containsKey(ratingGoodColorStorageKey) ||
        _preferences.containsKey(ratingEasyColorStorageKey);
  }

  AppState? _fallbackStateFromAppearancePreferences() {
    if (!_hasStoredAppearancePreferences()) return null;
    final seededState = seedState();
    return seededState.copyWith(
      appearance: _loadAppearancePreferences(seededState.appearance),
    );
  }

  AppearancePreferences _loadAppearancePreferences(
    AppearancePreferences fallback,
  ) {
    final themeSettingValue = _preferences.getString(themeSettingStorageKey);
    final viewingModeValue = _preferences.getString(viewingModeStorageKey);
    final fontFamilyValue = _preferences.getString(fontFamilyStorageKey);
    return fallback.copyWith(
      themeSetting: themeSettingValue == null
          ? fallback.themeSetting
          : themeSettingFromName(themeSettingValue),
      viewingMode: viewingModeValue == null
          ? fallback.viewingMode
          : viewingModeFromName(viewingModeValue),
      fontFamily: fontFamilyValue == null
          ? fallback.fontFamily
          : appFontFamilyFromName(fontFamilyValue),
      accentColorValue:
          _preferences.getInt(accentColorStorageKey) ??
          fallback.accentColorValue,
      stateNewColorValue:
          _preferences.getInt(learningStateNewColorStorageKey) ??
          fallback.stateNewColorValue,
      stateLearningColorValue:
          _preferences.getInt(learningStateLearningColorStorageKey) ??
          fallback.stateLearningColorValue,
      stateMasteryColorValue:
          _preferences.getInt(learningStateMasteryColorStorageKey) ??
          fallback.stateMasteryColorValue,
      actionAgainColorValue:
          _preferences.getInt(ratingAgainColorStorageKey) ??
          fallback.actionAgainColorValue,
      actionHardColorValue:
          _preferences.getInt(ratingHardColorStorageKey) ??
          fallback.actionHardColorValue,
      actionGoodColorValue:
          _preferences.getInt(ratingGoodColorStorageKey) ??
          fallback.actionGoodColorValue,
      actionEasyColorValue:
          _preferences.getInt(ratingEasyColorStorageKey) ??
          fallback.actionEasyColorValue,
    );
  }
}
