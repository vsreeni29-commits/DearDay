import 'package:material_ui/material_ui.dart';

import '../core/day_time.dart';

/// The colours of one part of the day, from the approved design.
class Sky {
  const Sky({
    required this.part,
    required this.sky,
    required this.rings,
    required this.sun,
    required this.hills,
    required this.ground,
    required this.ink,
    required this.soft,
    required this.onSky,
    required this.now,
    required this.nowInk,
    required this.gold,
    required this.goldInk,
    required this.action,
    required this.actionInk,
    required this.tick,
    required this.tickInk,
  });

  final DayPart part;
  final Color sky, sun, ground, ink, soft, onSky, now, nowInk;

  /// Outer to inner, and back to front.
  final List<Color> rings, hills;

  /// The chosen tab or date, main buttons, and done marks.
  final Color gold, goldInk, action, actionInk, tick, tickInk;

  Color get deep => hills[2];
  bool get dark => part == DayPart.night;

  static Sky of(DayPart part) => _skies[part.index];
}

const _white = Color(0xFFFFFFFF);
const _skies = [
  Sky(
    part: DayPart.morning,
    sky: Color(0xFFFFB41F),
    rings: [Color(0xFFFFC548), Color(0xFFFFD776), Color(0xFFFFE9A6)],
    sun: Color(0xFFFF4B3E),
    hills: [Color(0xFFF98A2B), Color(0xFFE4513B), Color(0xFF8E1F45)],
    ground: Color(0xFFFFEBA6),
    ink: Color(0xFF4A1030),
    soft: Color(0xFF7A3350),
    onSky: Color(0xFF4A1030),
    now: Color(0xFFD7263D),
    nowInk: _white,
    gold: Color(0xFFFFC93C),
    goldInk: Color(0xFF4A1030),
    action: Color(0xFF8E1F45),
    actionInk: _white,
    tick: Color(0xFF8E1F45),
    tickInk: _white,
  ),
  Sky(
    part: DayPart.afternoon,
    sky: Color(0xFF0A78D1),
    rings: [Color(0xFF2C96E8), Color(0xFF5DB7F5), Color(0xFF9BDCFD)],
    sun: Color(0xFFFFE03A),
    hills: [Color(0xFF1FC492), Color(0xFF0A9A7A), Color(0xFF075F63)],
    ground: Color(0xFFDDF3FF),
    ink: Color(0xFF06294A),
    soft: Color(0xFF2F567A),
    onSky: _white,
    now: Color(0xFFFFD92E),
    nowInk: Color(0xFF06294A),
    gold: Color(0xFFFFD92E),
    goldInk: Color(0xFF06294A),
    action: Color(0xFF075F63),
    actionInk: _white,
    tick: Color(0xFF075F63),
    tickInk: _white,
  ),
  Sky(
    part: DayPart.evening,
    sky: Color(0xFFCF1F6D),
    rings: [Color(0xFFEC4568), Color(0xFFFB6A50), Color(0xFFFF9A3D)],
    sun: Color(0xFFFFD63F),
    hills: [Color(0xFFA81D7C), Color(0xFF74176B), Color(0xFF470F52)],
    ground: Color(0xFFFFE0DA),
    ink: Color(0xFF470F45),
    soft: Color(0xFF7B3A6C),
    onSky: _white,
    now: Color(0xFFFFB92B),
    nowInk: Color(0xFF470F45),
    gold: Color(0xFFFFB92B),
    goldInk: Color(0xFF470F45),
    action: Color(0xFF470F52),
    actionInk: _white,
    tick: Color(0xFF470F52),
    tickInk: _white,
  ),
  Sky(
    part: DayPart.night,
    sky: Color(0xFF1C1F7A),
    rings: [Color(0xFF2A2F96), Color(0xFF3A42B4), Color(0xFF4E59D2)],
    sun: Color(0xFFFFF0B8),
    hills: [Color(0xFF171A66), Color(0xFF10124E), Color(0xFF0A0B36)],
    ground: Color(0xFF14164F),
    ink: Color(0xFFF6F3FF),
    soft: Color(0xFFC3C4F2),
    onSky: _white,
    now: Color(0xFFFFD65A),
    nowInk: Color(0xFF14164F),
    gold: Color(0xFFFFD65A),
    goldInk: Color(0xFF14164F),
    action: Color(0xFFFFD65A),
    actionInk: Color(0xFF14164F),
    tick: Color(0xFF66E0B4),
    tickInk: Color(0xFF14164F),
  ),
];

/// Coral, mint, azure, lemon, lilac, pink. Text on them is always [cardInk].
const cardColours = [
  Color(0xFFFF8E80), Color(0xFF66E0B4), Color(0xFF84CFFF), //
  Color(0xFFFFDD57), Color(0xFFCDAEFF), Color(0xFFFFA3CF),
];
const cardColourNames = ['Coral', 'Mint', 'Azure', 'Lemon', 'Lilac', 'Pink'];
const cardInk = Color(0xFF2B0F33);

/// Text in the app's own font. [width] runs from 75 (narrow) to 125 (wide).
TextStyle anek(double size, {double weight = 400, double width = 100, Color? color, double height = 1.2}) => TextStyle(
  fontFamily: 'Anek',
  fontFamilyFallback: const ['Emoji'],
  fontSize: size,
  height: height,
  color: color,
  fontWeight: FontWeight.values[(weight / 100).round().clamp(1, 9) - 1],
  fontVariations: [FontVariation('wght', weight), FontVariation('wdth', width)],
  leadingDistribution: TextLeadingDistribution.even,
);

/// Emoji are drawn without the app font, so the device's own emoji are used.
const emojiFonts = ['Emoji', 'Noto Color Emoji', 'Segoe UI Emoji'];
TextStyle emojiStyle(double size) => TextStyle(fontFamily: emojiFonts.first, fontFamilyFallback: emojiFonts, fontSize: size, height: 1.15);

/// Reads the sky that the screen around it is wearing.
class SkyScope extends InheritedWidget {
  const SkyScope({super.key, required this.sky, required super.child});
  final Sky sky;
  static Sky of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<SkyScope>()!.sky;
  @override
  bool updateShouldNotify(SkyScope old) => old.sky != sky;
}

ThemeData themeFor(Sky s) {
  final scheme = ColorScheme(
    brightness: s.dark ? Brightness.dark : Brightness.light,
    primary: s.action,
    onPrimary: s.actionInk,
    primaryContainer: s.gold,
    onPrimaryContainer: s.goldInk,
    secondary: s.gold,
    onSecondary: s.goldInk,
    secondaryContainer: s.gold,
    onSecondaryContainer: s.goldInk,
    tertiary: s.sky,
    onTertiary: s.onSky,
    error: s.dark ? const Color(0xFFFF9C90) : const Color(0xFFB3123A),
    onError: s.dark ? s.ground : _white,
    surface: s.ground,
    onSurface: s.ink,
    onSurfaceVariant: s.soft,
    outline: s.soft,
    outlineVariant: s.soft.withValues(alpha: .4),
    surfaceContainerLowest: s.ground,
    surfaceContainerLow: s.ground,
    surfaceContainer: s.ground,
    surfaceContainerHigh: s.ground,
    surfaceContainerHighest: Color.lerp(s.ground, s.sky, .28)!,
    inverseSurface: s.deep,
    onInverseSurface: _white,
    surfaceTint: Colors.transparent,
  );
  final body = anek(18, color: s.ink, height: 1.3);
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(24));
  final button = ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(Size(64, 52)),
    padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 20, vertical: 8)),
    textStyle: WidgetStatePropertyAll(anek(18, weight: 700)),
    shape: WidgetStatePropertyAll(shape),
  );
  return ThemeData(
    colorScheme: scheme,
    // On Windows, Flutter would make buttons smaller than 48 by itself.
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    fontFamily: 'Anek',
    fontFamilyFallback: const ['Emoji'],
    scaffoldBackgroundColor: s.ground,
    textTheme: TextTheme(
      headlineLarge: anek(34, weight: 750, width: 112, color: s.ink, height: 1.1),
      headlineMedium: anek(28, weight: 700, width: 112, color: s.ink, height: 1.1),
      headlineSmall: anek(24, weight: 700, width: 108, color: s.ink, height: 1.15),
      titleLarge: anek(22, weight: 700, width: 106, color: s.ink),
      titleMedium: anek(19, weight: 650, color: s.ink),
      titleSmall: anek(17, weight: 650, color: s.ink),
      bodyLarge: body,
      bodyMedium: anek(17, color: s.ink, height: 1.3),
      bodySmall: anek(16, color: s.soft, height: 1.3),
      labelLarge: anek(18, weight: 700, color: s.ink),
      labelMedium: anek(16, weight: 550, color: s.ink),
      labelSmall: anek(15, weight: 550, color: s.ink),
    ),
    filledButtonTheme: FilledButtonThemeData(style: button),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: button.copyWith(
        side: WidgetStatePropertyAll(BorderSide(color: s.soft, width: 2)),
        foregroundColor: WidgetStatePropertyAll(s.ink),
      ),
    ),
    textButtonTheme: TextButtonThemeData(style: button.copyWith(foregroundColor: WidgetStatePropertyAll(s.ink))),
    iconButtonTheme: const IconButtonThemeData(style: ButtonStyle(minimumSize: WidgetStatePropertyAll(Size(48, 48)))),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: s.dark ? s.rings[0] : _white,
      hintStyle: anek(18, color: s.soft),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(color: s.action, width: 2.5),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: s.ground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
      titleTextStyle: anek(24, weight: 700, width: 106, color: s.ink),
      contentTextStyle: body,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: s.ground,
      modalBackgroundColor: s.ground,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: s.deep,
      contentTextStyle: anek(17, color: _white, height: 1.3),
      actionTextColor: s.gold,
      behavior: SnackBarBehavior.floating,
      shape: shape,
    ),
    listTileTheme: ListTileThemeData(iconColor: s.ink, textColor: s.ink, minVerticalPadding: 12),
    switchTheme: SwitchThemeData(
      trackColor: WidgetStateProperty.resolveWith((v) => v.contains(WidgetState.selected) ? s.action : null),
      thumbColor: WidgetStateProperty.resolveWith((v) => v.contains(WidgetState.selected) ? s.actionInk : null),
    ),
    timePickerTheme: TimePickerThemeData(
      backgroundColor: s.ground,
      dialBackgroundColor: s.dark ? s.rings[0] : _white,
      dialHandColor: s.action,
      hourMinuteColor: WidgetStateColor.resolveWith((v) => v.contains(WidgetState.selected) ? s.gold : (s.dark ? s.rings[0] : _white)),
      hourMinuteTextColor: WidgetStateColor.resolveWith((v) => v.contains(WidgetState.selected) ? s.goldInk : s.ink),
      dayPeriodColor: WidgetStateColor.resolveWith((v) => v.contains(WidgetState.selected) ? s.gold : Colors.transparent),
      dayPeriodTextColor: WidgetStateColor.resolveWith((v) => v.contains(WidgetState.selected) ? s.goldInk : s.ink),
    ),
  );
}
