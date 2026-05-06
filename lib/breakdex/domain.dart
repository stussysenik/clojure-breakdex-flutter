import 'dart:convert';

import 'package:flutter/material.dart';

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

const defaultAccentColorValue = 0xFF1F5EFF;
const defaultStateNewColorValue = 0xFFE45D7A;
const defaultStateLearningColorValue = 0xFF2F6BFF;
const defaultStateReviewColorValue = 0xFF0D9F9A;
const defaultStateMasteryColorValue = 0xFF1F8A70;
const defaultActionAgainColorValue = 0xFFC23B2A;
const defaultActionHardColorValue = 0xFFB7791F;
const defaultActionGoodColorValue = 0xFF1F7A4F;
const defaultActionEasyColorValue = 0xFF0D9F9A;

ThemeSetting themeSettingFromName(String? value) =>
    ThemeSetting.values.firstWhere(
      (entry) => entry.name == value,
      orElse: () => ThemeSetting.system,
    );

ViewingMode viewingModeFromName(String? value) => ViewingMode.values.firstWhere(
  (entry) => entry.name == value,
  orElse: () => ViewingMode.standard,
);

AppFontFamily appFontFamilyFromName(String? value) =>
    AppFontFamily.values.firstWhere(
      (entry) => entry.name == value,
      orElse: () => AppFontFamily.inter,
    );

AccentPreset accentPresetFromName(String? value) =>
    AccentPreset.values.firstWhere(
      (entry) => entry.name == value,
      orElse: () => AccentPreset.blue,
    );

int accentColorValueForPreset(AccentPreset preset) => switch (preset) {
  AccentPreset.blue => defaultAccentColorValue,
  AccentPreset.violet => 0xFF6929C4,
  AccentPreset.purple => 0xFF8A3FFC,
  AccentPreset.coral => 0xFFDA1E28,
  AccentPreset.amber => 0xFFFF6F00,
  AccentPreset.emerald => 0xFF198038,
  AccentPreset.teal => 0xFF08BDBA,
  AccentPreset.sky => 0xFF33B1FF,
  AccentPreset.magenta => 0xFFE040FB,
  AccentPreset.pink => 0xFFFF7EB6,
  AccentPreset.gold => 0xFFD4A017,
  AccentPreset.neutral => 0xFFA2AAB4,
};

AccentPreset? accentPresetForColorValue(int value) => switch (value) {
  defaultAccentColorValue => AccentPreset.blue,
  0xFF6929C4 => AccentPreset.violet,
  0xFF8A3FFC => AccentPreset.purple,
  0xFFDA1E28 => AccentPreset.coral,
  0xFFFF6F00 => AccentPreset.amber,
  0xFF198038 => AccentPreset.emerald,
  0xFF08BDBA => AccentPreset.teal,
  0xFF33B1FF => AccentPreset.sky,
  0xFFE040FB => AccentPreset.magenta,
  0xFFFF7EB6 => AccentPreset.pink,
  0xFFD4A017 => AccentPreset.gold,
  0xFFA2AAB4 => AccentPreset.neutral,
  _ => null,
};

Color colorFromValue(int value) => Color(value);

class AppearancePreferences {
  const AppearancePreferences({
    required this.themeSetting,
    required this.viewingMode,
    required this.fontFamily,
    required this.accentPreset,
    this.accentColorValue = defaultAccentColorValue,
    this.stateNewColorValue = defaultStateNewColorValue,
    this.stateLearningColorValue = defaultStateLearningColorValue,
    this.stateReviewColorValue = defaultStateReviewColorValue,
    this.stateMasteryColorValue = defaultStateMasteryColorValue,
    this.actionAgainColorValue = defaultActionAgainColorValue,
    this.actionHardColorValue = defaultActionHardColorValue,
    this.actionGoodColorValue = defaultActionGoodColorValue,
    this.actionEasyColorValue = defaultActionEasyColorValue,
  });

  final ThemeSetting themeSetting;
  final ViewingMode viewingMode;
  final AppFontFamily fontFamily;
  final AccentPreset accentPreset;
  final int accentColorValue;
  final int stateNewColorValue;
  final int stateLearningColorValue;
  final int stateReviewColorValue;
  final int stateMasteryColorValue;
  final int actionAgainColorValue;
  final int actionHardColorValue;
  final int actionGoodColorValue;
  final int actionEasyColorValue;

  static const defaults = AppearancePreferences(
    themeSetting: ThemeSetting.system,
    viewingMode: ViewingMode.standard,
    fontFamily: AppFontFamily.inter,
    accentPreset: AccentPreset.blue,
    accentColorValue: defaultAccentColorValue,
    stateNewColorValue: defaultStateNewColorValue,
    stateLearningColorValue: defaultStateLearningColorValue,
    stateReviewColorValue: defaultStateReviewColorValue,
    stateMasteryColorValue: defaultStateMasteryColorValue,
    actionAgainColorValue: defaultActionAgainColorValue,
    actionHardColorValue: defaultActionHardColorValue,
    actionGoodColorValue: defaultActionGoodColorValue,
    actionEasyColorValue: defaultActionEasyColorValue,
  );

  AppearancePreferences copyWith({
    ThemeSetting? themeSetting,
    ViewingMode? viewingMode,
    AppFontFamily? fontFamily,
    AccentPreset? accentPreset,
    int? accentColorValue,
    int? stateNewColorValue,
    int? stateLearningColorValue,
    int? stateReviewColorValue,
    int? stateMasteryColorValue,
    int? actionAgainColorValue,
    int? actionHardColorValue,
    int? actionGoodColorValue,
    int? actionEasyColorValue,
  }) {
    return AppearancePreferences(
      themeSetting: themeSetting ?? this.themeSetting,
      viewingMode: viewingMode ?? this.viewingMode,
      fontFamily: fontFamily ?? this.fontFamily,
      accentPreset: accentPreset ?? this.accentPreset,
      accentColorValue: accentColorValue ?? this.accentColorValue,
      stateNewColorValue: stateNewColorValue ?? this.stateNewColorValue,
      stateLearningColorValue:
          stateLearningColorValue ?? this.stateLearningColorValue,
      stateReviewColorValue:
          stateReviewColorValue ?? this.stateReviewColorValue,
      stateMasteryColorValue:
          stateMasteryColorValue ?? this.stateMasteryColorValue,
      actionAgainColorValue:
          actionAgainColorValue ?? this.actionAgainColorValue,
      actionHardColorValue: actionHardColorValue ?? this.actionHardColorValue,
      actionGoodColorValue: actionGoodColorValue ?? this.actionGoodColorValue,
      actionEasyColorValue: actionEasyColorValue ?? this.actionEasyColorValue,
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
    this.videoPath,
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
  final String? videoPath;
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
    String? videoPath,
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
      videoPath: videoPath ?? this.videoPath,
      comboHints: comboHints ?? this.comboHints,
    );
  }
}

class ComboEntry {
  const ComboEntry({
    required this.id,
    required this.name,
    required this.notes,
    required this.moveIds,
    required this.level,
    required this.focusScore,
    required this.createdAt,
    required this.lastTrainedAt,
  });

  final String id;
  final String name;
  final String notes;
  final List<String> moveIds;
  final MoveLevel level;
  final int focusScore;
  final DateTime createdAt;
  final DateTime lastTrainedAt;

  ComboEntry copyWith({
    String? id,
    String? name,
    String? notes,
    List<String>? moveIds,
    MoveLevel? level,
    int? focusScore,
    DateTime? createdAt,
    DateTime? lastTrainedAt,
  }) {
    return ComboEntry(
      id: id ?? this.id,
      name: name ?? this.name,
      notes: notes ?? this.notes,
      moveIds: moveIds ?? this.moveIds,
      level: level ?? this.level,
      focusScore: focusScore ?? this.focusScore,
      createdAt: createdAt ?? this.createdAt,
      lastTrainedAt: lastTrainedAt ?? this.lastTrainedAt,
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
    required this.combos,
    required this.query,
    required this.appearance,
    required this.reviewSession,
  });

  final List<MoveEntry> moves;
  final List<ComboEntry> combos;
  final String query;
  final AppearancePreferences appearance;
  final ReviewSession reviewSession;

  AppState copyWith({
    List<MoveEntry>? moves,
    List<ComboEntry>? combos,
    String? query,
    AppearancePreferences? appearance,
    ReviewSession? reviewSession,
  }) {
    return AppState(
      moves: moves ?? this.moves,
      combos: combos ?? this.combos,
      query: query ?? this.query,
      appearance: appearance ?? this.appearance,
      reviewSession: reviewSession ?? this.reviewSession,
    );
  }
}

MoveEntry? _moveById(List<MoveEntry> moves, String moveId) {
  for (final move in moves) {
    if (move.id == moveId) return move;
  }
  return null;
}

ComboEntry _rebuildComboFromMoves(
  ComboEntry combo,
  List<MoveEntry> moves, {
  List<String>? moveIds,
}) {
  final nextMoveIds = List<String>.from(moveIds ?? combo.moveIds);
  final stepMoves = nextMoveIds
      .map((moveId) => _moveById(moves, moveId))
      .whereType<MoveEntry>()
      .toList();

  if (stepMoves.isEmpty) {
    return combo.copyWith(moveIds: const [], focusScore: 0);
  }

  var focusScore = stepMoves.first.focusScore;
  var level = stepMoves.first.level;
  var lastTrainedAt = stepMoves.first.lastTrainedAt;

  for (final move in stepMoves.skip(1)) {
    if (move.focusScore > focusScore) {
      focusScore = move.focusScore;
      level = move.level;
    }
    if (move.lastTrainedAt.isAfter(lastTrainedAt)) {
      lastTrainedAt = move.lastTrainedAt;
    }
  }

  return combo.copyWith(
    moveIds: stepMoves.map((move) => move.id).toList(),
    level: level,
    focusScore: focusScore,
    lastTrainedAt: lastTrainedAt,
  );
}

List<ComboEntry> _syncCombosForMoves(List<ComboEntry> combos, List<MoveEntry> moves) {
  return combos
      .map((combo) => _rebuildComboFromMoves(combo, moves))
      .where((combo) => combo.moveIds.isNotEmpty)
      .toList();
}

ComboEntry _buildComboEntry(
  AppState state, {
  required String id,
  required String name,
  required String notes,
  required List<String> moveIds,
  ComboEntry? existing,
}) {
  final base = existing ??
      ComboEntry(
        id: id,
        name: name,
        notes: notes,
        moveIds: moveIds,
        level: MoveLevel.newMove,
        focusScore: 0,
        createdAt: DateTime.now(),
        lastTrainedAt: DateTime.now(),
      );
  return _rebuildComboFromMoves(
    base.copyWith(name: name, notes: notes, moveIds: List<String>.from(moveIds)),
    state.moves,
  );
}

// ============================================================
// Business logic — re-exported from CLJD runtime
// ============================================================

Map<String, Object?> appStateToSnapshot(AppState state) =>
    Map<String, Object?>.from(codec.app_state_to_snapshot(state));

String encodeAppState(AppState state) => jsonEncode(appStateToSnapshot(state));

AppState? appStateFromEncoded(String source) {
  try {
    final decoded = jsonDecode(source);
    return appStateFromSnapshot(decoded);
  } on FormatException {
    return null;
  } on TypeError {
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
    cljd.set_theme_setting(state, v);
AppState setViewingMode(AppState state, ViewingMode v) =>
    cljd.set_viewing_mode(state, v);
AppState setFontFamily(AppState state, AppFontFamily v) =>
    cljd.set_font_family(state, v);
AppState setAccentPreset(AppState state, AccentPreset v) => state.copyWith(
  appearance: state.appearance.copyWith(
    accentPreset: v,
    accentColorValue: accentColorValueForPreset(v),
  ),
);
AppState setAccentColorValue(AppState state, int v) => state.copyWith(
  appearance: state.appearance.copyWith(
    accentColorValue: v,
    accentPreset: accentPresetForColorValue(v) ?? state.appearance.accentPreset,
  ),
);
AppState resetAccentColorValue(AppState state) =>
    setAccentPreset(state, AccentPreset.blue);
AppState setMoveLevelColorValue(
  AppState state,
  MoveLevel level,
  int v,
) => state.copyWith(
  appearance: switch (level) {
    MoveLevel.newMove => state.appearance.copyWith(stateNewColorValue: v),
    MoveLevel.learning => state.appearance.copyWith(stateLearningColorValue: v),
    MoveLevel.review => state.appearance.copyWith(stateReviewColorValue: v),
    MoveLevel.mastery => state.appearance.copyWith(stateMasteryColorValue: v),
  },
);
AppState resetMoveLevelColorValues(AppState state) => state.copyWith(
  appearance: state.appearance.copyWith(
    stateNewColorValue: defaultStateNewColorValue,
    stateLearningColorValue: defaultStateLearningColorValue,
    stateReviewColorValue: defaultStateReviewColorValue,
    stateMasteryColorValue: defaultStateMasteryColorValue,
  ),
);
AppState setRatingColorValue(AppState state, ReviewRating rating, int v) =>
    state.copyWith(
      appearance: switch (rating) {
        ReviewRating.again => state.appearance.copyWith(
          actionAgainColorValue: v,
        ),
        ReviewRating.hard => state.appearance.copyWith(actionHardColorValue: v),
        ReviewRating.good => state.appearance.copyWith(actionGoodColorValue: v),
        ReviewRating.easy => state.appearance.copyWith(actionEasyColorValue: v),
      },
    );
AppState resetRatingColorValues(AppState state) => state.copyWith(
  appearance: state.appearance.copyWith(
    actionAgainColorValue: defaultActionAgainColorValue,
    actionHardColorValue: defaultActionHardColorValue,
    actionGoodColorValue: defaultActionGoodColorValue,
    actionEasyColorValue: defaultActionEasyColorValue,
  ),
);
AppState setQuery(AppState state, String v) => cljd.set_query(state, v);
AppState addMove(AppState state, String name, String category, String notes) {
  final nextState = cljd.add_move(state, name, category, notes) as AppState;
  return nextState.copyWith(
    combos: _syncCombosForMoves(state.combos, nextState.moves),
  );
}
AppState editMove(
  AppState state,
  String moveId,
  String name,
  String category,
  String notes,
) {
  final nextState =
      cljd.edit_move(state, moveId, name, category, notes) as AppState;
  return nextState.copyWith(
    combos: _syncCombosForMoves(state.combos, nextState.moves),
  );
}
AppState deleteMove(AppState state, String moveId) {
  final nextState = cljd.delete_move(state, moveId);
  return nextState.copyWith(
    combos: _syncCombosForMoves(state.combos, nextState.moves),
  );
}
AppState updateMoveLevel(AppState state, String moveId, MoveLevel level) {
  final nextState = cljd.update_move_level(state, moveId, level);
  return nextState.copyWith(
    combos: _syncCombosForMoves(state.combos, nextState.moves),
  );
}
AppState rateCurrentMove(AppState state, ReviewRating rating) {
  final nextState = cljd.rate_current_move(state, rating);
  return nextState.copyWith(
    combos: _syncCombosForMoves(state.combos, nextState.moves),
  );
}
AppState saveCombo(
  AppState state, {
  String? comboId,
  required String name,
  String notes = '',
  required List<String> moveIds,
}) {
  final trimmedName = name.trim();
  if (trimmedName.isEmpty || moveIds.isEmpty) return state;

  final existing = comboId == null
      ? null
      : state.combos.cast<ComboEntry?>().firstWhere(
          (combo) => combo?.id == comboId,
          orElse: () => null,
        );
  final nextCombo = _buildComboEntry(
    state,
    id: comboId ?? '${trimmedName.toLowerCase().replaceAll(RegExp(r"[^a-z0-9]+"), "-")}-${DateTime.now().microsecondsSinceEpoch}',
    name: trimmedName,
    notes: notes.trim(),
    moveIds: moveIds,
    existing: existing,
  );

  final nextCombos = existing == null
      ? [nextCombo, ...state.combos]
      : state.combos
            .map((combo) => combo.id == existing.id ? nextCombo : combo)
            .toList();
  return state.copyWith(combos: nextCombos);
}
AppState deleteCombo(AppState state, String comboId) => state.copyWith(
  combos: state.combos.where((combo) => combo.id != comboId).toList(),
);

// Selectors
List<MoveEntry> visibleMoves(AppState state) =>
    cljd.visible_moves(state) as List<MoveEntry>;
List<ComboEntry> visibleCombos(AppState state) =>
    cljd.visible_combos(state) as List<ComboEntry>;
List<MoveEntry> dueMoves(AppState state) =>
    cljd.due_moves(state) as List<MoveEntry>;
MoveEntry? currentReviewMove(AppState state) =>
    cljd.current_review_move(state) as MoveEntry?;
List<MoveEntry> comboStepMoves(AppState state, ComboEntry combo) =>
    cljd.combo_step_moves(state, combo) as List<MoveEntry>;
Map<MoveLevel, int> moveCountsByLevel(AppState state) =>
    Map<MoveLevel, int>.from(cljd.move_counts_by_level(state));
Map<String, int> moveCountsByCategory(AppState state) =>
    Map<String, int>.from(cljd.move_counts_by_category(state));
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
