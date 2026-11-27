import 'package:material_ui/material_ui.dart';

/// Cores usadas nos protótipos.
class Cores {
  static const azul = Color(0xFF2B78D6);
  static const azulClaro = Color(0xFFD6E6FB);
  static const azulTexto = Color(0xFF1D5BB0);
  static const verde = Color(0xFF2E7D32);
  static const verdeClaro = Color(0xFFCFE9CF);
  static const verdeTexto = Color(0xFF1E6B22);
  static const amareloClaro = Color(0xFFF8DCA0);
  static const amareloTexto = Color(0xFF7A4F00);
  static const cinzaClaro = Color(0xFFE3E3E3);
  static const cinzaTexto = Color(0xFF444444);
  static const rosaClaro = Color(0xFFF3D9F0);
  static const rosaTexto = Color(0xFF7A2A70);
  static const vermelho = Color(0xFFB3261E);
  static const borda = Color(0xFFD4D4D4);
  static const fundoFoto = Color(0xFFF4F4F2);
}

ThemeData temaApp() {
  final borda = OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: const BorderSide(color: Cores.borda),
  );
  return ThemeData(
    useMaterial3: true,
    colorSchemeSeed: Cores.azul,
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      elevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: borda,
      enabledBorder: borda,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Cores.azul,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        foregroundColor: Colors.black87,
        side: const BorderSide(color: Cores.borda),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
  );
}
