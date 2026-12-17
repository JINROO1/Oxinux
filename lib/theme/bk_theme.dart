import 'package:flutter/material.dart';

/// Values transcribed from the mockup's THEMES and buildDart export.
class BkSeed {
  const BkSeed(this.name, this.accent, this.secondary, this.ink, this.terminal);
  final String name;
  final Color accent, secondary, ink, terminal;

  static const fosforo = BkSeed('Fósforo', Color(0xff3bff8b), Color(0xff38e1ff),
      Color(0xff03130a), Color(0xff0a120d));
  static const all = [
    fosforo,
    BkSeed('Ámbar CRT', Color(0xffffb020), Color(0xffff6a3d), Color(0xff1a0e00),
        Color(0xff120e07)),
    BkSeed('Plasma', Color(0xffff4fa3), Color(0xff9d6bff), Color(0xff1a0410),
        Color(0xff120a10)),
    BkSeed('Hielo', Color(0xff38e1ff), Color(0xff7cffb2), Color(0xff031014),
        Color(0xff081014)),
  ];
}

enum BkCursor { block, bar, line }

@immutable
class BkTokens extends ThemeExtension<BkTokens> {
  const BkTokens({
    this.seed = BkSeed.fosforo,
    this.fs = 1,
    this.lh = 1.4,
    this.op = .94,
    this.cursor = BkCursor.block,
    this.scan = true,
    this.ligatures = true,
    this.haptics = false,
  });
  final BkSeed seed;
  final double fs;
  final double lh;
  final double op;
  final BkCursor cursor;
  final bool scan;
  final bool ligatures;
  final bool haptics;
  static const background = Color(0xff0a0f0d);
  static const surface = Color(0xff151e1a);
  static const surfaceLow = Color(0xff101714);
  static const borderSubtle = Color(0xff24312a);
  static const elevated = Color(0xff1b2620);
  static const border = Color(0xff31423a);
  static const text = Color(0xffe9f5ee);
  static const muted = Color(0xff93a89c);
  static const ok = Color(0xff34d97b);
  static const warn = Color(0xffffb020);
  static const error = Color(0xffff5c5c);
  static const info = Color(0xff38e1ff);
  static const magenta = Color(0xffff4fa3);
  static const radius = 20.0;

  @override
  BkTokens copyWith({
    BkSeed? seed,
    double? fs,
    double? lh,
    double? op,
    BkCursor? cursor,
    bool? scan,
    bool? ligatures,
    bool? haptics,
  }) =>
      BkTokens(
        seed: seed ?? this.seed,
        fs: fs ?? this.fs,
        lh: lh ?? this.lh,
        op: op ?? this.op,
        cursor: cursor ?? this.cursor,
        scan: scan ?? this.scan,
        ligatures: ligatures ?? this.ligatures,
        haptics: haptics ?? this.haptics,
      );

  @override
  BkTokens lerp(covariant BkTokens? other, double t) {
    if (other == null) return this;
    return BkTokens(
      seed: BkSeed(
        t < .5 ? seed.name : other.seed.name,
        Color.lerp(seed.accent, other.seed.accent, t)!,
        Color.lerp(seed.secondary, other.seed.secondary, t)!,
        Color.lerp(seed.ink, other.seed.ink, t)!,
        Color.lerp(seed.terminal, other.seed.terminal, t)!,
      ),
      fs: fs + (other.fs - fs) * t,
      lh: lh + (other.lh - lh) * t,
      op: op + (other.op - op) * t,
      cursor: t < .5 ? cursor : other.cursor,
      scan: t < .5 ? scan : other.scan,
      ligatures: t < .5 ? ligatures : other.ligatures,
      haptics: t < .5 ? haptics : other.haptics,
    );
  }
}

ThemeData buildBkTheme(BkTokens tokens) {
  final seed = tokens.seed;
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    colorScheme: ColorScheme.dark(
      primary: seed.accent,
      secondary: seed.secondary,
      onPrimary: seed.ink,
      surface: BkTokens.surface,
      onSurface: BkTokens.text,
      error: BkTokens.error,
    ),
    scaffoldBackgroundColor: BkTokens.background,
    textTheme: _scaleTextTheme(
        base.textTheme.apply(
          fontFamily: 'SpaceGrotesk',
          bodyColor: BkTokens.text,
          displayColor: BkTokens.text,
        ),
        tokens.fs),
    extensions: [tokens],
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStatePropertyAll(seed.accent.withValues(alpha: .35)),
      thickness: const WidgetStatePropertyAll(4),
      radius: const Radius.circular(8),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: BkTokens.surface,
      indicatorColor: seed.accent.withValues(alpha: .14),
    ),
  );
}

// Some Material text styles have no explicit font size. Scale only concrete
// sizes rather than calling TextTheme.apply(fontSizeFactor: ...), which asserts.
TextTheme _scaleTextTheme(TextTheme theme, double factor) {
  TextStyle? scale(TextStyle? style) {
    if (style?.fontSize == null) return style;
    return style!.copyWith(fontSize: style.fontSize! * factor);
  }

  return theme.copyWith(
    displayLarge: scale(theme.displayLarge),
    displayMedium: scale(theme.displayMedium),
    displaySmall: scale(theme.displaySmall),
    headlineLarge: scale(theme.headlineLarge),
    headlineMedium: scale(theme.headlineMedium),
    headlineSmall: scale(theme.headlineSmall),
    titleLarge: scale(theme.titleLarge),
    titleMedium: scale(theme.titleMedium),
    titleSmall: scale(theme.titleSmall),
    bodyLarge: scale(theme.bodyLarge),
    bodyMedium: scale(theme.bodyMedium),
    bodySmall: scale(theme.bodySmall),
    labelLarge: scale(theme.labelLarge),
    labelMedium: scale(theme.labelMedium),
    labelSmall: scale(theme.labelSmall),
  );
}
