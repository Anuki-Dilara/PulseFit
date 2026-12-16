import 'package:material_ui/material_ui.dart';

import 'colors.dart';

class PulseFitTheme {
  PulseFitTheme._();

  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: PulseFitColors.background,

    colorScheme: ColorScheme.fromSeed(
      seedColor: PulseFitColors.secondary,
      brightness: Brightness.light,
      primary: PulseFitColors.primary,
      secondary: PulseFitColors.secondary,
      surface: PulseFitColors.surface,
      error: PulseFitColors.error,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: PulseFitColors.background,
      foregroundColor: PulseFitColors.textPrimary,
      elevation: 0,
      centerTitle: false,
    ),

    fontFamily: 'Roboto',
  );
}
