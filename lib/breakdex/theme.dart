import 'package:flutter/material.dart';

import '../cljd-out/breakdex/theme/core.dart' as cljd;
import 'domain.dart';

abstract final class BreakdexSpacing {
  static const double screenEdge = 20;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

abstract final class BreakdexRadius {
  static const double xs = 6;
  static const double sm = 10;
  static const double md = 16;
  static const double lg = 22;
  static const double xl = 30;
}

abstract final class BreakdexMotion {
  static const fast = Duration(milliseconds: 150);
  static const moderate = Duration(milliseconds: 240);
  static const Curve productive = Curves.easeInOutCubic;
}

abstract final class BreakdexColors {
  static const lightBg = Color(0xFFF8FAFC);
  static const lightCard = Color(0xFFFFFFFF);
  static const lightFill = Color(0xFFF1F5F9);
  static const lightText = Color(0xFF0B0D12);
  static const lightSecondary = Color(0xFF5A6272);
  static const lightSeparator = Color(0xFFD9E0EA);

  static const darkBg = Color(0xFF090B10);
  static const darkCard = Color(0xFF11141B);
  static const darkFill = Color(0xFF1A1F29);
  static const darkText = Color(0xFFF7FAFF);
  static const darkSecondary = Color(0xFFA7B1C2);
  static const darkSeparator = Color(0xFF283041);

  static const monoLightBg = Color(0xFFF7F7F7);
  static const monoLightCard = Color(0xFFFFFFFF);
  static const monoLightFill = Color(0xFFF0F0F0);
  static const monoLightText = Color(0xFF111111);
  static const monoLightSecondary = Color(0xFF5F5F5F);
  static const monoLightSeparator = Color(0xFF111111);

  static const monoDarkBg = Color(0xFF090909);
  static const monoDarkCard = Color(0xFF111111);
  static const monoDarkFill = Color(0xFF181818);
  static const monoDarkText = Color(0xFFF4F4F4);
  static const monoDarkSecondary = Color(0xFFB3B3B3);
  static const monoDarkSeparator = Color(0xFFF4F4F4);

  static const stateNew = Color(0xFFE45D7A);
  static const stateLearning = Color(0xFF2F6BFF);
  static const stateReview = Color(0xFF0D9F9A);
  static const stateMastery = Color(0xFF1F8A70);

  static const actionAgain = Color(0xFFC23B2A);
  static const actionHard = Color(0xFFB7791F);
  static const actionGood = Color(0xFF1F7A4F);
  static const actionEasy = Color(0xFF0D9F9A);
}

abstract final class BreakdexShadows {
  static List<BoxShadow> soft(Brightness brightness) => [
    BoxShadow(
      color: brightness == Brightness.light
          ? const Color(0x140F0B08)
          : const Color(0x42000000),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> raised(Brightness brightness) => [
    BoxShadow(
      color: brightness == Brightness.light
          ? const Color(0x1A0F0B08)
          : const Color(0x52000000),
      blurRadius: 22,
      offset: const Offset(0, 10),
    ),
  ];

  static List<BoxShadow> focus(Brightness brightness) => [
    BoxShadow(
      color: brightness == Brightness.light
          ? const Color(0x260F0B08)
          : const Color(0x66000000),
      blurRadius: 34,
      offset: const Offset(0, 16),
    ),
  ];

  static List<BoxShadow> layered(Brightness brightness) => [
    BoxShadow(
      color: brightness == Brightness.light
          ? const Color(0x0A0F0B08)
          : const Color(0x1A000000),
      blurRadius: 20,
      spreadRadius: 1,
    ),
    BoxShadow(
      color: brightness == Brightness.light
          ? const Color(0x1A0F0B08)
          : const Color(0x40000000),
      blurRadius: 16,
      offset: const Offset(0, 6),
    ),
  ];
}

enum BreakdexSurfaceTone { base, muted, emphasis }

@immutable
class BreakdexSemanticTheme extends ThemeExtension<BreakdexSemanticTheme> {
  const BreakdexSemanticTheme({
    required this.isMonoOutline,
    required this.stateNew,
    required this.stateLearning,
    required this.stateReview,
    required this.stateMastery,
    required this.actionAgain,
    required this.actionHard,
    required this.actionGood,
    required this.actionEasy,
  });

  final bool isMonoOutline;
  final Color stateNew;
  final Color stateLearning;
  final Color stateReview;
  final Color stateMastery;
  final Color actionAgain;
  final Color actionHard;
  final Color actionGood;
  final Color actionEasy;

  static BreakdexSemanticTheme of(BuildContext context) =>
      Theme.of(context).extension<BreakdexSemanticTheme>()!;

  Color colorForLevel(MoveLevel level) => switch (level) {
    MoveLevel.newMove => stateNew,
    MoveLevel.learning => stateLearning,
    MoveLevel.review => stateReview,
    MoveLevel.mastery => stateMastery,
  };

  Color colorForRating(ReviewRating rating) => switch (rating) {
    ReviewRating.again => actionAgain,
    ReviewRating.hard => actionHard,
    ReviewRating.good => actionGood,
    ReviewRating.easy => actionEasy,
  };

  @override
  BreakdexSemanticTheme copyWith({
    bool? isMonoOutline,
    Color? stateNew,
    Color? stateLearning,
    Color? stateReview,
    Color? stateMastery,
    Color? actionAgain,
    Color? actionHard,
    Color? actionGood,
    Color? actionEasy,
  }) {
    return BreakdexSemanticTheme(
      isMonoOutline: isMonoOutline ?? this.isMonoOutline,
      stateNew: stateNew ?? this.stateNew,
      stateLearning: stateLearning ?? this.stateLearning,
      stateReview: stateReview ?? this.stateReview,
      stateMastery: stateMastery ?? this.stateMastery,
      actionAgain: actionAgain ?? this.actionAgain,
      actionHard: actionHard ?? this.actionHard,
      actionGood: actionGood ?? this.actionGood,
      actionEasy: actionEasy ?? this.actionEasy,
    );
  }

  @override
  BreakdexSemanticTheme lerp(
    ThemeExtension<BreakdexSemanticTheme>? other,
    double t,
  ) {
    if (other is! BreakdexSemanticTheme) return this;
    return BreakdexSemanticTheme(
      isMonoOutline: t < 0.5 ? isMonoOutline : other.isMonoOutline,
      stateNew: Color.lerp(stateNew, other.stateNew, t) ?? stateNew,
      stateLearning:
          Color.lerp(stateLearning, other.stateLearning, t) ?? stateLearning,
      stateReview: Color.lerp(stateReview, other.stateReview, t) ?? stateReview,
      stateMastery:
          Color.lerp(stateMastery, other.stateMastery, t) ?? stateMastery,
      actionAgain: Color.lerp(actionAgain, other.actionAgain, t) ?? actionAgain,
      actionHard: Color.lerp(actionHard, other.actionHard, t) ?? actionHard,
      actionGood: Color.lerp(actionGood, other.actionGood, t) ?? actionGood,
      actionEasy: Color.lerp(actionEasy, other.actionEasy, t) ?? actionEasy,
    );
  }
}

@immutable
class BreakdexThemeSpec {
  const BreakdexThemeSpec({
    required this.isMonoOutline,
    required this.background,
    required this.surface,
    required this.fill,
    required this.text,
    required this.secondary,
    required this.separator,
    required this.effectiveAccent,
    required this.onPrimary,
    required this.semanticTheme,
    required this.fontFamily,
  });

  final bool isMonoOutline;
  final Color background;
  final Color surface;
  final Color fill;
  final Color text;
  final Color secondary;
  final Color separator;
  final Color effectiveAccent;
  final Color onPrimary;
  final BreakdexSemanticTheme semanticTheme;
  final String? fontFamily;
}

abstract final class BreakdexSurfaces {
  static BoxDecoration panel(
    BuildContext context, {
    BreakdexSurfaceTone tone = BreakdexSurfaceTone.base,
    bool raised = false,
    bool focused = false,
    double radius = BreakdexRadius.md,
    Color? borderColor,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final semantic = BreakdexSemanticTheme.of(context);

    final fill = switch (tone) {
      BreakdexSurfaceTone.base => colorScheme.surface,
      BreakdexSurfaceTone.muted =>
        semantic.isMonoOutline
            ? colorScheme.surface
            : colorScheme.surfaceContainerHighest,
      BreakdexSurfaceTone.emphasis =>
        semantic.isMonoOutline
            ? colorScheme.surface
            : Color.lerp(colorScheme.surface, colorScheme.primary, 0.08)!,
    };

    final outline =
        borderColor ??
        switch ((semantic.isMonoOutline, tone, focused)) {
          (true, _, true) => colorScheme.primary,
          (true, _, false) => colorScheme.outline,
          (false, BreakdexSurfaceTone.emphasis, _) =>
            colorScheme.primary.withValues(alpha: focused ? 0.34 : 0.18),
          (false, _, true) => colorScheme.primary.withValues(alpha: 0.24),
          (false, _, false) => colorScheme.outline.withValues(alpha: 0.24),
        };

    return BoxDecoration(
      color: fill,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: outline,
        width: semantic.isMonoOutline ? 1.2 : 1,
      ),
      boxShadow: focused
          ? BreakdexShadows.focus(theme.brightness)
          : raised
          ? BreakdexShadows.raised(theme.brightness)
          : BreakdexShadows.soft(theme.brightness),
    );
  }
}

ThemeMode themeModeFor(ThemeSetting setting) =>
    cljd.theme_mode_for(setting) as ThemeMode;

Color accentColorFor(AccentPreset preset) =>
    cljd.accent_color_for(preset) as Color;

ThemeData buildBreakdexTheme({
  required Brightness brightness,
  required AppearancePreferences appearance,
}) {
  final spec = cljd.theme_spec(brightness, appearance) as BreakdexThemeSpec;

  final colorScheme = ColorScheme(
    brightness: brightness,
    primary: spec.effectiveAccent,
    onPrimary: spec.onPrimary,
    secondary: spec.secondary,
    onSecondary: spec.text,
    error: spec.semanticTheme.actionAgain,
    onError: Colors.white,
    surface: spec.surface,
    onSurface: spec.text,
    surfaceContainerHighest: spec.fill,
    outline: spec.separator,
  );
  final textTheme = _textTheme(
    spec.text,
    spec.secondary,
    fontFamily: spec.fontFamily,
  );

  final buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(BreakdexRadius.lg),
  );

  return ThemeData(
    brightness: brightness,
    useMaterial3: true,
    fontFamily: spec.fontFamily,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: spec.background,
    canvasColor: spec.background,
    textTheme: textTheme,
    extensions: [spec.semanticTheme],
    appBarTheme: AppBarTheme(
      backgroundColor: spec.background,
      foregroundColor: spec.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: textTheme.headlineLarge,
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      },
    ),
    cardTheme: CardThemeData(
      color: spec.surface,
      margin: EdgeInsets.zero,
      elevation: 0,
      shadowColor: BreakdexShadows.soft(brightness).first.color,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(BreakdexRadius.md),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        elevation: 0,
        shadowColor: Colors.transparent,
        backgroundColor: spec.effectiveAccent,
        foregroundColor: colorScheme.onPrimary,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        shape: buttonShape,
        textStyle: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        shadowColor: Colors.transparent,
        backgroundColor: spec.effectiveAccent,
        foregroundColor: colorScheme.onPrimary,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        shape: buttonShape,
        textStyle: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: spec.text,
        backgroundColor: spec.surface,
        side: BorderSide(
          color: spec.separator,
          width: spec.isMonoOutline ? 1.2 : 1,
        ),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BreakdexRadius.sm),
        ),
        textStyle: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: spec.fill,
      selectedColor: spec.effectiveAccent,
      secondarySelectedColor: spec.effectiveAccent,
      showCheckmark: false,
      side: BorderSide(
        color: spec.separator.withValues(alpha: spec.isMonoOutline ? 1 : 0.45),
        width: spec.isMonoOutline ? 1.2 : 1,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(BreakdexRadius.sm),
      ),
      labelStyle: textTheme.bodySmall!.copyWith(color: spec.text),
      secondaryLabelStyle: textTheme.bodySmall!.copyWith(
        color: colorScheme.onPrimary,
        fontWeight: FontWeight.w600,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: BreakdexSpacing.sm,
        vertical: BreakdexSpacing.xs,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: spec.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(BreakdexRadius.lg),
        ),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: spec.separator,
      thickness: 1,
      space: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: spec.fill,
      hintStyle: textTheme.bodyMedium?.copyWith(color: spec.secondary),
      labelStyle: textTheme.bodySmall?.copyWith(color: spec.secondary),
      prefixIconColor: spec.secondary,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: BreakdexSpacing.md,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(BreakdexRadius.sm),
        borderSide: BorderSide(
          color: spec.separator.withValues(alpha: 0.4),
          width: spec.isMonoOutline ? 1.2 : 1,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(BreakdexRadius.sm),
        borderSide: BorderSide(
          color: spec.separator.withValues(alpha: 0.4),
          width: spec.isMonoOutline ? 1.2 : 1,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(BreakdexRadius.sm),
        borderSide: BorderSide(
          color: spec.effectiveAccent,
          width: spec.isMonoOutline ? 1.4 : 1.2,
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: spec.surface,
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: spec.text),
      actionTextColor: spec.effectiveAccent,
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: spec.surface,
      selectedItemColor: spec.effectiveAccent,
      unselectedItemColor: spec.secondary,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
      showSelectedLabels: true,
      showUnselectedLabels: true,
      selectedLabelStyle: textTheme.labelSmall?.copyWith(
        color: spec.effectiveAccent,
      ),
      unselectedLabelStyle: textTheme.labelSmall?.copyWith(
        color: spec.secondary,
      ),
    ),
  );
}

TextTheme _textTheme(
  Color textColor,
  Color secondaryColor, {
  required String? fontFamily,
}) {
  TextStyle style(
    double size,
    FontWeight weight, {
    double? height,
    double? letterSpacing,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
      color: color ?? textColor,
    );
  }

  return TextTheme(
    headlineLarge: style(30, FontWeight.w700, height: 36 / 30),
    headlineMedium: style(24, FontWeight.w600, height: 30 / 24),
    headlineSmall: style(20, FontWeight.w600, height: 26 / 20),
    titleLarge: style(30, FontWeight.w700, height: 36 / 30),
    titleMedium: style(16, FontWeight.w600),
    titleSmall: style(20, FontWeight.w600, height: 26 / 20),
    bodyLarge: style(16, FontWeight.w400, height: 24 / 16),
    bodyMedium: style(16, FontWeight.w400, height: 24 / 16),
    bodySmall: style(
      14,
      FontWeight.w400,
      height: 20 / 14,
      color: secondaryColor,
    ),
    labelLarge: style(12, FontWeight.w600, color: secondaryColor),
    labelSmall: style(
      12,
      FontWeight.w600,
      height: 16 / 12,
      letterSpacing: 1.2,
      color: secondaryColor,
    ),
  );
}
