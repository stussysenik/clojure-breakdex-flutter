import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'domain.dart';

abstract final class BreakdexSpacing {
  static const double screenEdge = 20;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
}

abstract final class BreakdexRadius {
  static const double sm = 10;
  static const double md = 16;
  static const double lg = 22;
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

  static const levelNew = Color(0xFFE45D7A);
  static const levelLearning = Color(0xFF2F6BFF);
  static const levelReview = Color(0xFF0D9F9A);
  static const levelMastery = Color(0xFF1F8A70);

  static const actionAgain = Color(0xFFC23B2A);
}

ThemeMode themeModeFor(ThemeSetting setting) {
  return switch (setting) {
    ThemeSetting.system => ThemeMode.system,
    ThemeSetting.dark => ThemeMode.dark,
    ThemeSetting.light => ThemeMode.light,
  };
}

Color accentColorFor(AccentPreset preset) {
  return switch (preset) {
    AccentPreset.blue => const Color(0xFF1F5EFF),
    AccentPreset.emerald => const Color(0xFF1F8A70),
    AccentPreset.coral => const Color(0xFFE45D7A),
    AccentPreset.gold => const Color(0xFFB7791F),
  };
}

ThemeData buildBreakdexTheme({
  required Brightness brightness,
  required AppearancePreferences appearance,
}) {
  final isDark = brightness == Brightness.dark;
  final isMono = appearance.viewingMode == ViewingMode.monoOutline;
  final accent = accentColorFor(appearance.accentPreset);

  final background = switch ((isDark, isMono)) {
    (false, false) => BreakdexColors.lightBg,
    (false, true) => BreakdexColors.monoLightBg,
    (true, false) => BreakdexColors.darkBg,
    (true, true) => BreakdexColors.monoDarkBg,
  };
  final surface = switch ((isDark, isMono)) {
    (false, false) => BreakdexColors.lightCard,
    (false, true) => BreakdexColors.monoLightCard,
    (true, false) => BreakdexColors.darkCard,
    (true, true) => BreakdexColors.monoDarkCard,
  };
  final fill = switch ((isDark, isMono)) {
    (false, false) => BreakdexColors.lightFill,
    (false, true) => BreakdexColors.monoLightFill,
    (true, false) => BreakdexColors.darkFill,
    (true, true) => BreakdexColors.monoDarkFill,
  };
  final text = switch ((isDark, isMono)) {
    (false, false) => BreakdexColors.lightText,
    (false, true) => BreakdexColors.monoLightText,
    (true, false) => BreakdexColors.darkText,
    (true, true) => BreakdexColors.monoDarkText,
  };
  final secondaryText = switch ((isDark, isMono)) {
    (false, false) => BreakdexColors.lightSecondary,
    (false, true) => BreakdexColors.monoLightSecondary,
    (true, false) => BreakdexColors.darkSecondary,
    (true, true) => BreakdexColors.monoDarkSecondary,
  };
  final separator = switch ((isDark, isMono)) {
    (false, false) => BreakdexColors.lightSeparator,
    (false, true) => BreakdexColors.monoLightSeparator,
    (true, false) => BreakdexColors.darkSeparator,
    (true, true) => BreakdexColors.monoDarkSeparator,
  };

  final scheme = ColorScheme.fromSeed(seedColor: accent, brightness: brightness)
      .copyWith(
        primary: accent,
        secondary: BreakdexColors.levelMastery,
        tertiary: BreakdexColors.levelReview,
        error: BreakdexColors.actionAgain,
        surface: surface,
        onSurface: text,
        outline: separator,
        shadow: Colors.black,
        surfaceContainerLowest: background,
        surfaceContainerLow: surface,
        surfaceContainer: fill,
        surfaceContainerHigh: fill,
        surfaceContainerHighest: fill,
      );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: background,
    canvasColor: background,
    textTheme: _textTheme(
      textColor: text,
      secondaryColor: secondaryText,
      family: appearance.fontFamily,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: background,
      foregroundColor: text,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: _headline(
        family: appearance.fontFamily,
        color: text,
        size: 24,
        weight: FontWeight.w700,
      ),
    ),
    cardTheme: CardThemeData(
      color: surface,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(BreakdexRadius.lg),
        side: BorderSide(
          color: isMono ? separator : separator.withValues(alpha: 0.24),
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: fill,
      selectedColor: accent.withValues(alpha: isMono ? 0.18 : 0.20),
      labelStyle: TextStyle(color: text, fontWeight: FontWeight.w500),
      side: BorderSide(
        color: isMono ? separator : separator.withValues(alpha: 0.35),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(BreakdexRadius.sm),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: BreakdexSpacing.sm,
        vertical: BreakdexSpacing.xs,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: accent.withValues(alpha: isMono ? 0.14 : 0.18),
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(
          color: text,
          fontWeight: FontWeight.w600,
          fontFamily: _resolvedFontFamily(appearance.fontFamily),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: fill,
      hintStyle: TextStyle(color: secondaryText),
      labelStyle: TextStyle(color: secondaryText),
      prefixIconColor: secondaryText,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: BreakdexSpacing.md,
        vertical: BreakdexSpacing.md,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(BreakdexRadius.md),
        borderSide: BorderSide(
          color: isMono ? separator : separator.withValues(alpha: 0.2),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(BreakdexRadius.md),
        borderSide: BorderSide(
          color: isMono ? separator : separator.withValues(alpha: 0.2),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(BreakdexRadius.md),
        borderSide: BorderSide(color: accent),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: surface,
      contentTextStyle: TextStyle(color: text),
      actionTextColor: accent,
    ),
    dividerTheme: DividerThemeData(color: separator.withValues(alpha: 0.3)),
  );
}

TextTheme _textTheme({
  required Color textColor,
  required Color secondaryColor,
  required AppFontFamily family,
}) {
  TextStyle style(
    double size,
    FontWeight weight, {
    double? height,
    double? letterSpacing,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: _resolvedFontFamily(family),
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
      color: color ?? textColor,
    );
  }

  return TextTheme(
    headlineMedium: style(24, FontWeight.w700, height: 1.2),
    headlineSmall: style(20, FontWeight.w600, height: 1.3),
    titleLarge: style(18, FontWeight.w600, height: 1.3),
    titleMedium: style(16, FontWeight.w600, height: 1.35),
    bodyLarge: style(16, FontWeight.w400, height: 1.5),
    bodyMedium: style(15, FontWeight.w400, height: 1.45),
    bodySmall: style(13, FontWeight.w400, height: 1.4, color: secondaryColor),
    labelLarge: style(13, FontWeight.w700, height: 1.3, letterSpacing: 0.3),
    labelMedium: style(
      12,
      FontWeight.w600,
      height: 1.2,
      letterSpacing: 0.2,
      color: secondaryColor,
    ),
  );
}

TextStyle _headline({
  required AppFontFamily family,
  required Color color,
  required double size,
  required FontWeight weight,
}) {
  return TextStyle(
    fontFamily: _resolvedFontFamily(family),
    color: color,
    fontSize: size,
    fontWeight: weight,
    height: 1.2,
  );
}

String? _resolvedFontFamily(AppFontFamily family) {
  return switch (family) {
    AppFontFamily.system => null,
    AppFontFamily.inter => null,
    AppFontFamily.spaceMono => switch (defaultTargetPlatform) {
      TargetPlatform.iOS || TargetPlatform.macOS => 'Menlo',
      _ => 'monospace',
    },
  };
}
