import 'package:material_ui/material_ui.dart';

abstract final class Space {
  static const xs = 4.0, sm = 8.0, md = 12.0, lg = 16.0, xl = 24.0, icon = 44.0;
}

ThemeData boardTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final colors =
      ColorScheme.fromSeed(
        seedColor: const Color(0xff0891b2),
        brightness: brightness,
      ).copyWith(
        primary: dark ? const Color(0xff67ddf4) : const Color(0xff007b99),
        primaryContainer: dark
            ? const Color(0xff104453)
            : const Color(0xffe6f6fa),
        surface: dark ? const Color(0xff10232d) : Colors.white,
        onSurface: dark ? const Color(0xffecf7fb) : const Color(0xff0f2530),
        onSurfaceVariant: dark
            ? const Color(0xffb2c3ce)
            : const Color(0xff586d80),
        outlineVariant: dark
            ? const Color(0xff34505f)
            : const Color(0xffdbe5ed),
        error: const Color(0xffe5484d),
      );
  return ThemeData(
    colorScheme: colors,
    appBarTheme: const AppBarTheme(scrolledUnderElevation: 0),
    dividerColor: colors.outlineVariant,
  );
}
