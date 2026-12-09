import 'package:material_ui/material_ui.dart';

/// Identidade visual "verde natureza": verdes de folha, creme de fundo e
/// terracota/mel como acentos. Letra Nunito (arredondada, fácil de ler grande).
abstract final class CoresSol {
  static const floresta = Color(0xFF2F5D46); // principal
  static const folha = Color(0xFF4E8A5E);
  static const salvia = Color(0xFFA8C3A0);
  static const brotos = Color(0xFFE3EEDD); // fundo verde bem claro
  static const creme = Color(0xFFF6F3EA); // fundo das telas
  static const areia = Color(0xFFE9E3D3); // bordas e divisórias
  static const terracota = Color(0xFFB5562F);
  static const terracotaClara = Color(0xFFF7E2D6);
  static const mel = Color(0xFFD99A2B);
  static const melClaro = Color(0xFFFBEFD3);
  static const texto = Color(0xFF1F2A22);
  static const textoSuave = Color(0xFF5E6B61);

  /// Dinheiro que entrou (recebi, sobrou) e que saiu (gastei, faltou, deve).
  static const entrou = Color(0xFF2E7D4F);
  static const saiu = terracota;
}

const _fonte = 'Nunito';

ThemeData temaSol() {
  final cores =
      ColorScheme.fromSeed(
        seedColor: CoresSol.floresta,
        dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
      ).copyWith(
        primary: CoresSol.floresta,
        onPrimary: Colors.white,
        primaryContainer: CoresSol.brotos,
        onPrimaryContainer: CoresSol.floresta,
        secondary: CoresSol.folha,
        tertiary: CoresSol.mel,
        tertiaryContainer: CoresSol.melClaro,
        onTertiaryContainer: const Color(0xFF5C3D00),
        error: CoresSol.terracota,
        errorContainer: CoresSol.terracotaClara,
        onErrorContainer: const Color(0xFF5A1F0A),
        surface: Colors.white,
        onSurface: CoresSol.texto,
        onSurfaceVariant: CoresSol.textoSuave,
        surfaceContainerHighest: CoresSol.brotos,
        outline: CoresSol.salvia,
        outlineVariant: CoresSol.areia,
      );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: cores,
    fontFamily: _fonte,
  );
  final t = base.textTheme;
  final textos = t
      .copyWith(
        headlineMedium: t.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
        headlineSmall: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        titleLarge: t.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        titleMedium: t.titleMedium?.copyWith(
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        bodyLarge: t.bodyLarge?.copyWith(fontSize: 17),
        bodyMedium: t.bodyMedium?.copyWith(fontSize: 16),
        labelLarge: t.labelLarge?.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      )
      .apply(bodyColor: CoresSol.texto, displayColor: CoresSol.texto);

  const pilula = StadiumBorder();
  const textoBotao = TextStyle(
    fontFamily: _fonte,
    fontSize: 18,
    fontWeight: FontWeight.w700,
  );

  return base.copyWith(
    textTheme: textos,
    scaffoldBackgroundColor: CoresSol.creme,
    appBarTheme: const AppBarTheme(
      backgroundColor: CoresSol.creme,
      foregroundColor: CoresSol.texto,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: _fonte,
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: CoresSol.texto,
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: CoresSol.areia),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: pilula,
        textStyle: textoBotao,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: pilula,
        textStyle: textoBotao,
        side: const BorderSide(color: CoresSol.salvia, width: 1.5),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(textStyle: textoBotao.copyWith(fontSize: 16)),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: CoresSol.floresta,
      foregroundColor: Colors.white,
      shape: StadiumBorder(),
      extendedTextStyle: textoBotao,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: CoresSol.salvia),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: CoresSol.floresta, width: 2),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      shape: const StadiumBorder(side: BorderSide(color: CoresSol.salvia)),
      selectedColor: CoresSol.brotos,
      backgroundColor: Colors.white,
      labelStyle: const TextStyle(
        fontFamily: _fonte,
        fontSize: 16,
        color: CoresSol.texto,
      ),
      checkmarkColor: CoresSol.floresta,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: CoresSol.floresta,
        selectedForegroundColor: Colors.white,
        backgroundColor: Colors.white,
        side: const BorderSide(color: CoresSol.salvia),
        textStyle: textoBotao.copyWith(fontSize: 16),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      titleTextStyle: const TextStyle(
        fontFamily: _fonte,
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: CoresSol.texto,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: CoresSol.floresta,
      contentTextStyle: const TextStyle(
        fontFamily: _fonte,
        fontSize: 16,
        color: Colors.white,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    dividerTheme: const DividerThemeData(color: CoresSol.areia),
    listTileTheme: const ListTileThemeData(iconColor: CoresSol.floresta),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: CoresSol.floresta,
      linearTrackColor: CoresSol.brotos,
    ),
  );
}
