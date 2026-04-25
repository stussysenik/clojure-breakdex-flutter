import 'dart:convert';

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

  ReviewSession record(ReviewRating rating) {
    return switch (rating) {
      ReviewRating.again => ReviewSession(
        again: again + 1,
        hard: hard,
        good: good,
        easy: easy,
      ),
      ReviewRating.hard => ReviewSession(
        again: again,
        hard: hard + 1,
        good: good,
        easy: easy,
      ),
      ReviewRating.good => ReviewSession(
        again: again,
        hard: hard,
        good: good + 1,
        easy: easy,
      ),
      ReviewRating.easy => ReviewSession(
        again: again,
        hard: hard,
        good: good,
        easy: easy + 1,
      ),
    };
  }

  Map<String, Object?> toJson() {
    return {'again': again, 'hard': hard, 'good': good, 'easy': easy};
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

Map<String, Object?> appStateToSnapshot(AppState state) {
  return {
    'moves': state.moves.map(_moveToJson).toList(growable: false),
    'query': state.query,
    'appearance': _appearanceToJson(state.appearance),
    'reviewSession': state.reviewSession.toJson(),
  };
}

String encodeAppState(AppState state) {
  return jsonEncode(appStateToSnapshot(state));
}

AppState? appStateFromEncoded(String source) {
  try {
    return appStateFromSnapshot(jsonDecode(source));
  } on FormatException {
    return null;
  }
}

AppState? appStateFromSnapshot(Object? snapshot) {
  if (snapshot is! Map) return null;

  final movesValue = snapshot['moves'];
  final query = snapshot['query'];
  final appearanceValue = snapshot['appearance'];
  final legacyDarkMode = snapshot['darkMode'];
  final reviewSessionValue = snapshot['reviewSession'];
  if (movesValue is! List || query is! String) {
    return null;
  }

  final moves = <MoveEntry>[];
  for (final value in movesValue) {
    final move = _moveFromJson(value);
    if (move == null) return null;
    moves.add(move);
  }

  final reviewSession = _reviewSessionFromJson(reviewSessionValue);
  if (reviewSession == null) return null;

  final appearance = _appearanceFromJson(
    appearanceValue,
    legacyDarkMode: legacyDarkMode,
  );
  if (appearance == null) return null;

  return AppState(
    moves: moves,
    query: query,
    appearance: appearance,
    reviewSession: reviewSession,
  );
}

AppState seedState() {
  final now = DateTime(2026, 4, 25);
  return AppState(
    query: '',
    appearance: AppearancePreferences.defaults,
    reviewSession: const ReviewSession(),
    moves: [
      MoveEntry(
        id: 'toprock-step-over',
        name: 'Step Over',
        category: 'Toprock',
        notes: 'Keep the chest lifted and land clean on the snare.',
        level: MoveLevel.learning,
        focusScore: 2,
        createdAt: now.subtract(const Duration(days: 21)),
        lastTrainedAt: now.subtract(const Duration(days: 2)),
        comboHints: const ['Six-Step', 'CC'],
      ),
      MoveEntry(
        id: 'six-step',
        name: 'Six-Step',
        category: 'Footwork',
        notes: 'Think in circles, not isolated steps.',
        level: MoveLevel.review,
        focusScore: 1,
        createdAt: now.subtract(const Duration(days: 30)),
        lastTrainedAt: now.subtract(const Duration(days: 1)),
        comboHints: const ['CC', 'Baby Freeze'],
      ),
      MoveEntry(
        id: 'baby-freeze',
        name: 'Baby Freeze',
        category: 'Freeze',
        notes: 'Stack elbow under the hip before lifting both feet.',
        level: MoveLevel.newMove,
        focusScore: 3,
        createdAt: now.subtract(const Duration(days: 7)),
        lastTrainedAt: now.subtract(const Duration(days: 3)),
        comboHints: const ['Chair Freeze'],
      ),
      MoveEntry(
        id: 'windmill',
        name: 'Windmill',
        category: 'Power',
        notes: 'Drive through shoulders first; legs only finish the motion.',
        level: MoveLevel.learning,
        focusScore: 2,
        createdAt: now.subtract(const Duration(days: 60)),
        lastTrainedAt: now.subtract(const Duration(days: 4)),
        comboHints: const ['Swipe'],
      ),
      MoveEntry(
        id: 'swipe',
        name: 'Swipe',
        category: 'Power',
        notes: 'Spot the landing and keep hips level through the jump.',
        level: MoveLevel.mastery,
        focusScore: 0,
        createdAt: now.subtract(const Duration(days: 90)),
        lastTrainedAt: now.subtract(const Duration(days: 5)),
        comboHints: const ['Windmill'],
      ),
    ],
  );
}

AppState setThemeSetting(AppState state, ThemeSetting themeSetting) {
  return state.copyWith(
    appearance: state.appearance.copyWith(themeSetting: themeSetting),
  );
}

AppState setViewingMode(AppState state, ViewingMode viewingMode) {
  return state.copyWith(
    appearance: state.appearance.copyWith(viewingMode: viewingMode),
  );
}

AppState setFontFamily(AppState state, AppFontFamily fontFamily) {
  return state.copyWith(
    appearance: state.appearance.copyWith(fontFamily: fontFamily),
  );
}

AppState setAccentPreset(AppState state, AccentPreset accentPreset) {
  return state.copyWith(
    appearance: state.appearance.copyWith(accentPreset: accentPreset),
  );
}

AppState setQuery(AppState state, String query) {
  return state.copyWith(query: query.trimLeft());
}

AppState addMove(
  AppState state, {
  required String name,
  String category = '',
  String notes = '',
}) {
  final trimmedName = name.trim();
  if (trimmedName.isEmpty) return state;
  final now = DateTime.now();
  final move = MoveEntry(
    id: '${_slug(trimmedName)}-${now.microsecondsSinceEpoch}',
    name: trimmedName,
    category: category.trim(),
    notes: notes.trim(),
    level: MoveLevel.newMove,
    focusScore: 2,
    createdAt: now,
    lastTrainedAt: now,
    comboHints: const [],
  );
  return state.copyWith(moves: [move, ...state.moves], query: '');
}

AppState editMove(
  AppState state, {
  required String moveId,
  required String name,
  String category = '',
  String notes = '',
}) {
  final trimmedName = name.trim();
  if (trimmedName.isEmpty) return state;

  var didUpdate = false;
  final moves = state.moves
      .map((move) {
        if (move.id != moveId) return move;
        didUpdate = true;
        return move.copyWith(
          name: trimmedName,
          category: category.trim(),
          notes: notes.trim(),
        );
      })
      .toList(growable: false);

  return didUpdate ? state.copyWith(moves: moves) : state;
}

AppState deleteMove(AppState state, String moveId) {
  final moves = state.moves
      .where((move) => move.id != moveId)
      .toList(growable: false);
  if (moves.length == state.moves.length) return state;
  return state.copyWith(moves: moves);
}

AppState updateMoveLevel(AppState state, String moveId, MoveLevel level) {
  return state.copyWith(
    moves: state.moves
        .map(
          (move) => move.id == moveId ? _applyManualLevel(move, level) : move,
        )
        .toList(growable: false),
  );
}

AppState rateCurrentMove(AppState state, ReviewRating rating) {
  final current = currentReviewMove(state);
  if (current == null) return state;
  return state.copyWith(
    reviewSession: state.reviewSession.record(rating),
    moves: state.moves
        .map(
          (move) => move.id == current.id ? _applyRating(move, rating) : move,
        )
        .toList(growable: false),
  );
}

List<MoveEntry> visibleMoves(AppState state) {
  final query = state.query.trim().toLowerCase();
  final filtered = query.isEmpty
      ? state.moves
      : state.moves.where((move) {
          return move.name.toLowerCase().contains(query) ||
              move.category.toLowerCase().contains(query) ||
              move.notes.toLowerCase().contains(query);
        });
  final result = filtered.toList(growable: false);
  result.sort((left, right) => left.name.compareTo(right.name));
  return result;
}

List<MoveEntry> dueMoves(AppState state) {
  final result = state.moves
      .where((move) => move.focusScore > 0)
      .toList(growable: false);
  result.sort((left, right) {
    final scoreCompare = right.focusScore.compareTo(left.focusScore);
    if (scoreCompare != 0) return scoreCompare;
    return left.lastTrainedAt.compareTo(right.lastTrainedAt);
  });
  return result;
}

MoveEntry? currentReviewMove(AppState state) {
  final due = dueMoves(state);
  return due.isEmpty ? null : due.first;
}

Map<MoveLevel, int> moveCountsByLevel(AppState state) {
  final counts = {
    MoveLevel.newMove: 0,
    MoveLevel.learning: 0,
    MoveLevel.review: 0,
    MoveLevel.mastery: 0,
  };
  for (final move in state.moves) {
    counts[move.level] = (counts[move.level] ?? 0) + 1;
  }
  return counts;
}

Map<String, int> moveCountsByCategory(AppState state) {
  final counts = <String, int>{};
  for (final move in state.moves) {
    final key = move.category.isEmpty ? 'Uncategorized' : move.category;
    counts[key] = (counts[key] ?? 0) + 1;
  }
  final entries = counts.entries.toList()
    ..sort(
      (left, right) => right.value != left.value
          ? right.value.compareTo(left.value)
          : left.key.compareTo(right.key),
    );
  return {for (final entry in entries) entry.key: entry.value};
}

List<String> flowSuggestions(AppState state) {
  final result = <String>[];
  for (final move in state.moves) {
    if (move.comboHints.isEmpty) continue;
    result.add('${move.name} -> ${move.comboHints.first}');
    if (result.length == 3) break;
  }
  if (result.isNotEmpty) return result;
  return state.moves.take(3).map((move) => move.name).toList(growable: false);
}

List<String> focusCategories(AppState state) {
  final categories = <String>{};
  for (final move in dueMoves(state)) {
    categories.add(move.category.isEmpty ? 'Uncategorized' : move.category);
    if (categories.length == 3) break;
  }
  return categories.toList(growable: false);
}

String levelLabel(MoveLevel level) {
  return switch (level) {
    MoveLevel.newMove => 'NEW',
    MoveLevel.learning => 'LEARNING',
    MoveLevel.review => 'REVIEW',
    MoveLevel.mastery => 'MASTERY',
  };
}

String ratingLabel(ReviewRating rating) {
  return switch (rating) {
    ReviewRating.again => 'Again',
    ReviewRating.hard => 'Hard',
    ReviewRating.good => 'Good',
    ReviewRating.easy => 'Easy',
  };
}

String themeSettingLabel(ThemeSetting setting) {
  return switch (setting) {
    ThemeSetting.system => 'System',
    ThemeSetting.dark => 'Dark',
    ThemeSetting.light => 'Light',
  };
}

String viewingModeLabel(ViewingMode mode) {
  return switch (mode) {
    ViewingMode.standard => 'Blue',
    ViewingMode.monoOutline => 'Marker',
  };
}

String fontFamilyLabel(AppFontFamily family) {
  return switch (family) {
    AppFontFamily.inter => 'Inter',
    AppFontFamily.outfit => 'Outfit',
    AppFontFamily.poppins => 'Poppins',
    AppFontFamily.jetBrainsMono => 'JetBrains Mono',
    AppFontFamily.system => 'System',
    AppFontFamily.spaceMono => 'Space Mono',
  };
}

String accentPresetLabel(AccentPreset preset) {
  return switch (preset) {
    AccentPreset.blue => 'Blue',
    AccentPreset.violet => 'Violet',
    AccentPreset.purple => 'Purple',
    AccentPreset.coral => 'Red',
    AccentPreset.amber => 'Amber',
    AccentPreset.emerald => 'Green',
    AccentPreset.teal => 'Teal',
    AccentPreset.sky => 'Sky',
    AccentPreset.magenta => 'Magenta',
    AccentPreset.pink => 'Pink',
    AccentPreset.gold => 'Gold',
    AccentPreset.neutral => 'Neutral',
  };
}

MoveEntry _applyManualLevel(MoveEntry move, MoveLevel level) {
  return move.copyWith(
    level: level,
    focusScore: _baseFocusFor(level),
    lastTrainedAt: DateTime.now(),
  );
}

MoveEntry _applyRating(MoveEntry move, ReviewRating rating) {
  final nextLevel = switch (rating) {
    ReviewRating.again => _downgrade(move.level),
    ReviewRating.hard => move.level,
    ReviewRating.good => _upgrade(move.level),
    ReviewRating.easy => MoveLevel.mastery,
  };
  final nextFocus = switch (rating) {
    ReviewRating.again => (move.focusScore + 1).clamp(1, 4),
    ReviewRating.hard => move.focusScore > 1 ? move.focusScore - 1 : 1,
    ReviewRating.good => move.focusScore > 0 ? move.focusScore - 1 : 0,
    ReviewRating.easy => 0,
  };
  return move.copyWith(
    level: nextLevel,
    focusScore: nextFocus,
    lastTrainedAt: DateTime.now(),
  );
}

MoveLevel _upgrade(MoveLevel level) {
  return switch (level) {
    MoveLevel.newMove => MoveLevel.learning,
    MoveLevel.learning => MoveLevel.review,
    MoveLevel.review => MoveLevel.mastery,
    MoveLevel.mastery => MoveLevel.mastery,
  };
}

MoveLevel _downgrade(MoveLevel level) {
  return switch (level) {
    MoveLevel.mastery => MoveLevel.review,
    MoveLevel.review => MoveLevel.learning,
    MoveLevel.learning => MoveLevel.newMove,
    MoveLevel.newMove => MoveLevel.newMove,
  };
}

int _baseFocusFor(MoveLevel level) {
  return switch (level) {
    MoveLevel.mastery => 0,
    MoveLevel.review => 1,
    MoveLevel.learning => 2,
    MoveLevel.newMove => 3,
  };
}

String _slug(String value) {
  return value
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
}

Map<String, Object?> _moveToJson(MoveEntry move) {
  return {
    'id': move.id,
    'name': move.name,
    'category': move.category,
    'notes': move.notes,
    'level': move.level.name,
    'focusScore': move.focusScore,
    'createdAt': move.createdAt.toIso8601String(),
    'lastTrainedAt': move.lastTrainedAt.toIso8601String(),
    'comboHints': move.comboHints,
  };
}

MoveEntry? _moveFromJson(Object? value) {
  if (value is! Map) return null;

  final id = value['id'];
  final name = value['name'];
  final category = value['category'];
  final notes = value['notes'];
  final level = _moveLevelFromName(value['level']);
  final focusScore = value['focusScore'];
  final createdAt = _dateTimeFromValue(value['createdAt']);
  final lastTrainedAt = _dateTimeFromValue(value['lastTrainedAt']);
  final comboHints = _stringListFromValue(value['comboHints']);
  if (id is! String ||
      name is! String ||
      category is! String ||
      notes is! String ||
      level == null ||
      focusScore is! int ||
      createdAt == null ||
      lastTrainedAt == null ||
      comboHints == null) {
    return null;
  }

  return MoveEntry(
    id: id,
    name: name,
    category: category,
    notes: notes,
    level: level,
    focusScore: focusScore,
    createdAt: createdAt,
    lastTrainedAt: lastTrainedAt,
    comboHints: comboHints,
  );
}

ReviewSession? _reviewSessionFromJson(Object? value) {
  if (value is! Map) return null;
  final again = value['again'];
  final hard = value['hard'];
  final good = value['good'];
  final easy = value['easy'];
  if (again is! int || hard is! int || good is! int || easy is! int) {
    return null;
  }
  return ReviewSession(again: again, hard: hard, good: good, easy: easy);
}

Map<String, Object?> _appearanceToJson(AppearancePreferences appearance) {
  return {
    'themeSetting': appearance.themeSetting.name,
    'viewingMode': appearance.viewingMode.name,
    'fontFamily': appearance.fontFamily.name,
    'accentPreset': appearance.accentPreset.name,
  };
}

AppearancePreferences? _appearanceFromJson(
  Object? value, {
  Object? legacyDarkMode,
}) {
  if (value == null) {
    return _appearanceFromLegacyDarkMode(legacyDarkMode);
  }
  if (value is! Map) return null;

  final themeSetting = _enumValue(
    ThemeSetting.values,
    value['themeSetting'],
    fallback: _appearanceFromLegacyDarkMode(legacyDarkMode)?.themeSetting,
  );
  final viewingMode = _enumValue(
    ViewingMode.values,
    value['viewingMode'],
    fallback: AppearancePreferences.defaults.viewingMode,
  );
  final fontFamily = _enumValue(
    AppFontFamily.values,
    value['fontFamily'],
    fallback: AppearancePreferences.defaults.fontFamily,
  );
  final accentPreset = _enumValue(
    AccentPreset.values,
    value['accentPreset'],
    fallback: AppearancePreferences.defaults.accentPreset,
  );
  if (themeSetting == null ||
      viewingMode == null ||
      fontFamily == null ||
      accentPreset == null) {
    return null;
  }

  return AppearancePreferences(
    themeSetting: themeSetting,
    viewingMode: viewingMode,
    fontFamily: fontFamily,
    accentPreset: accentPreset,
  );
}

AppearancePreferences? _appearanceFromLegacyDarkMode(Object? legacyDarkMode) {
  if (legacyDarkMode == null) return AppearancePreferences.defaults;
  if (legacyDarkMode is! bool) return null;
  return AppearancePreferences.defaults.copyWith(
    themeSetting: legacyDarkMode ? ThemeSetting.dark : ThemeSetting.light,
  );
}

T? _enumValue<T extends Enum>(List<T> values, Object? raw, {T? fallback}) {
  if (raw is! String) return fallback;
  for (final value in values) {
    if (value.name == raw) return value;
  }
  return fallback;
}

MoveLevel? _moveLevelFromName(Object? value) {
  if (value is! String) return null;
  for (final level in MoveLevel.values) {
    if (level.name == value) return level;
  }
  return null;
}

DateTime? _dateTimeFromValue(Object? value) {
  return value is String ? DateTime.tryParse(value) : null;
}

List<String>? _stringListFromValue(Object? value) {
  if (value is! List) return null;
  final result = <String>[];
  for (final entry in value) {
    if (entry is! String) return null;
    result.add(entry);
  }
  return result;
}
