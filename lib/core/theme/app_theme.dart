import 'package:flutter/material.dart';

import 'app_palette.dart';

abstract final class AppTheme {
  static const _heading = 'BalooBhaijaan2';
  static const _body = 'Tajawal';

  static final ThemeData light = _build(AppPalette.light, Brightness.light);
  static final ThemeData dark = _build(AppPalette.dark, Brightness.dark);

  static ThemeData _build(AppPalette p, Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: p.primary,
      brightness: brightness,
    ).copyWith(
      primary: p.link,
      onPrimary: brightness == Brightness.light ? p.onPrimary : p.background,
      surface: p.background,
      onSurface: p.text,
      outline: p.border,
    );

    TextStyle heading(double size, FontWeight weight, Color color) => TextStyle(
          fontFamily: _heading,
          fontSize: size,
          fontWeight: weight,
          height: 1.4,
          color: color,
        );
    TextStyle body(double size, FontWeight weight, Color color) => TextStyle(
          fontFamily: _body,
          fontSize: size,
          fontWeight: weight,
          height: 1.5,
          color: color,
        );
    OutlineInputBorder inputBorder(Color color, double width) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: _body,
      scaffoldBackgroundColor: p.background,
      extensions: [p],
      iconTheme: IconThemeData(color: p.link, size: 24),
      textTheme: TextTheme(
        displaySmall: heading(44, FontWeight.w700, p.title),
        headlineMedium: heading(26, FontWeight.w700, p.title),
        titleLarge: heading(19, FontWeight.w600, p.text),
        titleMedium: heading(17, FontWeight.w600, p.text),
        bodyLarge: body(17, FontWeight.w400, p.text),
        bodyMedium: body(15, FontWeight.w400, p.text),
        bodySmall: body(14, FontWeight.w400, p.muted),
        labelLarge: body(16, FontWeight.w700, p.text),
        labelMedium: body(15, FontWeight.w500, p.text),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.primary,
          foregroundColor: p.onPrimary,
          minimumSize: const Size(64, 48),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontFamily: _heading,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.link,
          minimumSize: const Size(48, 44),
          textStyle: const TextStyle(
            fontFamily: _body,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? p.primary
              : const Color(0xFFA898B8),
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: p.accent(NoteTint.rose),
        inactiveTrackColor: p.border,
        thumbColor: p.accent(NoteTint.rose),
        trackHeight: 6,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surface,
        hintStyle: body(16, FontWeight.w400, p.muted),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: inputBorder(p.border, 1),
        enabledBorder: inputBorder(p.border, 1),
        focusedBorder: inputBorder(p.link, 2),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.background,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF3B2A4A),
        contentTextStyle:
            body(15, FontWeight.w500, const Color(0xFFF3ECF8)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    );
  }
}
