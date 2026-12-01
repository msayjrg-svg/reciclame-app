import 'package:material_ui/material_ui.dart';

/// Paleta tomada del prototipo v5: índigo/morado como color principal,
/// verde para acciones positivas y estados "conectado".
abstract final class ReciclameColors {
  static const indigo = Color(0xFF3D2FB5);
  static const violet = Color(0xFF6C3CE9);
  static const green = Color(0xFF16A34A);
  static const amber = Color(0xFFF5B301);
  static const background = Color(0xFFF6F7FB);
}

ThemeData buildReciclameTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: ReciclameColors.indigo,
    primary: ReciclameColors.indigo,
    secondary: ReciclameColors.green,
    tertiary: ReciclameColors.amber,
    surface: Colors.white,
  );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: ReciclameColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: ReciclameColors.indigo,
      foregroundColor: Colors.white,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
  );
}
