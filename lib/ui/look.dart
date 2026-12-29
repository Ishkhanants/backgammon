import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Colours of the app around the board: lamp-lit wood, ivory, madder, saffron.
abstract final class Tone {
  static const night = Color(0xFF17110E);
  static const panel = Color(0xFF241A15);
  static const raised = Color(0xFF32251E);
  static const line = Color(0xFF49372C);
  static const ivory = Color(0xFFF3E7D3);
  static const muted = Color(0xFFBCA994);
  static const madder = Color(0xFFB23A2E);
  static const saffron = Color(0xFFE2A93B);
}

const _display = TextStyle(
  fontFamily: 'Alegreya',
  fontFamilyFallback: ['NotoSerifArmenian'],
  fontWeight: FontWeight.w700,
  color: Tone.ivory,
  height: 1.12,
);

/// A large title that shrinks until its longest word fits on one line. Armenian
/// words can be wider than a phone at full size and would be cut in two.
class BigTitle extends StatelessWidget {
  const BigTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.displaySmall!;
    return LayoutBuilder(
      builder: (context, box) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: style),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout();
        final fit = math.min(1.0, box.maxWidth / (painter.minIntrinsicWidth + 1));
        painter.dispose();
        return Text(text, style: style.copyWith(fontSize: style.fontSize! * fit));
      },
    );
  }
}

ThemeData appTheme() {
  const scheme = ColorScheme.dark(
    primary: Tone.madder,
    onPrimary: Tone.ivory,
    secondary: Tone.saffron,
    onSecondary: Tone.night,
    surface: Tone.night,
    onSurface: Tone.ivory,
    onSurfaceVariant: Tone.muted,
    outline: Tone.line,
    surfaceContainerHigh: Tone.panel,
    surfaceContainerLow: Tone.panel,
  );
  const shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(10)),
  );
  final base = ThemeData(colorScheme: scheme, scaffoldBackgroundColor: Tone.night);
  return base.copyWith(
    textTheme: base.textTheme
        .apply(bodyColor: Tone.ivory, displayColor: Tone.ivory)
        .copyWith(
          displaySmall: _display.copyWith(fontSize: 40),
          headlineMedium: _display.copyWith(fontSize: 28),
          titleLarge: _display.copyWith(fontSize: 22),
          titleMedium: _display.copyWith(fontSize: 18),
        ),
    appBarTheme: AppBarTheme(
      backgroundColor: Tone.night,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: _display.copyWith(fontSize: 24),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: shape,
        minimumSize: const Size(64, 52),
        textStyle: base.textTheme.labelLarge!.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: shape,
        foregroundColor: Tone.ivory,
        side: const BorderSide(color: Tone.line),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        minimumSize: const Size(64, 52),
        textStyle: base.textTheme.labelLarge!.copyWith(fontSize: 16),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: Tone.ivory,
        minimumSize: const Size(48, 48),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Tone.panel,
      titleTextStyle: _display.copyWith(fontSize: 22),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Tone.panel,
      surfaceTintColor: Colors.transparent,
    ),
    dividerTheme: const DividerThemeData(color: Tone.line, space: 1),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: Tone.raised,
      contentTextStyle: TextStyle(color: Tone.ivory, fontSize: 15),
      behavior: SnackBarBehavior.floating,
    ),
  );
}
