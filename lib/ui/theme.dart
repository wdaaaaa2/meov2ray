import 'package:flutter/material.dart';
import 'package:dynamic_color/dynamic_color.dart';

class AppTheme {
  static const seed = Color(0xFFD4A017);

  static ThemeData _build(ColorScheme scheme) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
    );
  }

  static Widget wrap(Widget Function(ThemeData light, ThemeData dark) builder) {
    return DynamicColorBuilder(
      builder: (lightDynamic, darkDynamic) {
        final light = _build(
          lightDynamic?.harmonized() ??
              ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.light),
        );
        final dark = _build(
          darkDynamic?.harmonized() ??
              ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark),
        );
        return builder(light, dark);
      },
    );
  }
}
