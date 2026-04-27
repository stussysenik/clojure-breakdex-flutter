import 'dart:convert';

import '../cljd-out/breakdex/domain/codec.dart' as codec;
import '../cljd-out/breakdex/domain/core.dart' as cljd;

// ============================================================
// Type definitions — shared data contract
// ============================================================

enum MoveLevel { newMove, learning, review, mastery }

enum ReviewRating { again, hard, good, easy }

enum ThemeSetting { system, dark, light }

enum ViewingMode { standard, monoOutline }

enum AppFontFamily { inter, outfit, poppins, spaceMono, jetBrainsMono, system }

enum AccentPreset {
  blue,
  violet,
  purple,
  coral,
  amber,
  emerald,
  teal,
  sky,
  magenta,
  pink,
  gold,
  neutral,
}

class AppearancePreferences {
  const AppearancePreferences({
    required this.themeSetting,
    required this.viewingMode,
    required this.fontFamily,
    required this.accentPreset,
  });

  final ThemeSetting themeSetting;
  final ViewingMode viewingMode;
  final AppFontFamily fontFamily;
  final AccentPreset accentPreset;

  static const defaults = AppearancePreferences(
    themeSetting: ThemeSetting.system,
    viewingMode: ViewingMode.standard,
    fontFamily: AppFontFamily.inter,
    accentPreset: AccentPreset.blue,
  );

  AppearancePreferences copyWith({
    ThemeSetting? themeSetting,
    ViewingMode? viewingMode,
    AppFontFamily? fontFamily,
    AccentPreset? accentPreset,
  }) {
    return AppearancePreferences(
      themeSetting: themeSetting ?? this.themeSetting,
      viewingMode: viewingMode ?? this.viewingMode,
      fontFamily: fontFamily ?? this.fontFamily,
      accentPreset: accentPreset ?? this.accentPreset,
    );
  }
}

class MoveEntry {
  const MoveEntry({
    required this.id,
    required this.name,
    required this.category,
    required this.notes,
    required this.level,
    required this.focusScore,
    required this.createdAt,
    required this.lastTrainedAt,
    required this.comboHints,
  });

  final String id;
  final String name;
  final String category;
  final String notes;
  final MoveLevel level;
  final int focusScore;
  final DateTime createdAt;
  final DateTime lastTrainedAt;
  final List<String> comboHints;

  MoveEntry copyWith({
    String? id,
    String? name,
    String? category,
    String? notes,
    MoveLevel? level,
    int? focusScore,
    DateTime? createdAt,
    DateTime? lastTrainedAt,
    List<String>? comboHints,
  }) {
    return MoveEntry(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      notes: notes ?? this.notes,
      level: level ?? this.level,
      focusScore: focusScore ?? this.focusScore,
      createdAt: createdAt ?? this.createdAt,
      lastTrainedAt: lastTrainedAt ?? this.lastTrainedAt,
      comboHints: comboHints ?? this.comboHints,
    );
  }
}

class ReviewSession {
  const ReviewSession({
    this.again = 0,
    this.hard = 0,
    this.good = 0,
    this.easy = 0,
  });

  final int again;
  final int hard;
  final int good;
  final int easy;

  int get total => again + hard + good + easy;

  int get accuracy {
    if (total == 0) return 100;
    return (((hard + good + easy) / total) * 100).round();
  }
}

class AppState {
  const AppState({
    required this.moves,
    required this.query,
    required this.appearance,
    required this.reviewSession,
  });

  final List<MoveEntry> moves;
  final String query;
  final AppearancePreferences appearance;
  final ReviewSession reviewSession;

  AppState copyWith({
    List<MoveEntry>? moves,
    String? query,
    AppearancePreferences? appearance,
    ReviewSession? reviewSession,
  }) {
    return AppState(
      moves: moves ?? this.moves,
      query: query ?? this.query,
      appearance: appearance ?? this.appearance,
      reviewSession: reviewSession ?? this.reviewSession,
    );
  }
}

// ============================================================
// Business logic — re-exported from CLJD runtime
// ============================================================

Map<String, Object?> appStateToSnapshot(AppState state) =>
    Map<String, Object?>.from(codec.app_state_to_snapshot(state) as Map);

String encodeAppState(AppState state) => jsonEncode(appStateToSnapshot(state));

AppState? appStateFromEncoded(String source) {
  try {
    final decoded = jsonDecode(source);
    return appStateFromSnapshot(decoded);
  } on FormatException {
    return null;
  }
}

AppState? appStateFromSnapshot(Object? snapshot) =>
    codec.app_state_from_snapshot(
          snapshot is Map ? Map<String, Object?>.from(snapshot) : snapshot,
        )
        as AppState?;

// Seed
AppState seedState() => cljd.seed_state() as AppState;

// Reducers
AppState setThemeSetting(AppState state, ThemeSetting v) =>
    cljd.set_theme_setting(state, v) as AppState;
AppState setViewingMode(AppState state, ViewingMode v) =>
    cljd.set_viewing_mode(state, v) as AppState;
AppState setFontFamily(AppState state, AppFontFamily v) =>
    cljd.set_font_family(state, v) as AppState;
AppState setAccentPreset(AppState state, AccentPreset v) =>
    cljd.set_accent_preset(state, v) as AppState;
AppState setQuery(AppState state, String v) =>
    cljd.set_query(state, v) as AppState;
AppState addMove(AppState state, String name, String category, String notes) =>
    cljd.add_move(state, name, category, notes) as AppState;
AppState editMove(
  AppState state,
  String moveId,
  String name,
  String category,
  String notes,
) => cljd.edit_move(state, moveId, name, category, notes) as AppState;
AppState deleteMove(AppState state, String moveId) =>
    cljd.delete_move(state, moveId) as AppState;
AppState updateMoveLevel(AppState state, String moveId, MoveLevel level) =>
    cljd.update_move_level(state, moveId, level) as AppState;
AppState rateCurrentMove(AppState state, ReviewRating rating) =>
    cljd.rate_current_move(state, rating) as AppState;

// Selectors
List<MoveEntry> visibleMoves(AppState state) =>
    cljd.visible_moves(state) as List<MoveEntry>;
List<MoveEntry> dueMoves(AppState state) =>
    cljd.due_moves(state) as List<MoveEntry>;
MoveEntry? currentReviewMove(AppState state) =>
    cljd.current_review_move(state) as MoveEntry?;
Map<MoveLevel, int> moveCountsByLevel(AppState state) =>
    Map<MoveLevel, int>.from(cljd.move_counts_by_level(state) as Map);
Map<String, int> moveCountsByCategory(AppState state) =>
    Map<String, int>.from(cljd.move_counts_by_category(state) as Map);
List<String> flowSuggestions(AppState state) =>
    cljd.flow_suggestions(state) as List<String>;
List<String> focusCategories(AppState state) =>
    cljd.focus_categories(state) as List<String>;

// Labels
String levelLabel(MoveLevel level) => cljd.level_label(level) as String;
String ratingLabel(ReviewRating rating) => cljd.rating_label(rating) as String;
String themeSettingLabel(ThemeSetting setting) =>
    cljd.theme_setting_label(setting) as String;
String viewingModeLabel(ViewingMode mode) =>
    cljd.viewing_mode_label(mode) as String;
String fontFamilyLabel(AppFontFamily family) =>
    cljd.font_family_label(family) as String;
String accentPresetLabel(AccentPreset preset) =>
    cljd.accent_preset_label(preset) as String;
