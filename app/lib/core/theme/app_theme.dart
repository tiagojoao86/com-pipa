import 'package:flutter/material.dart';

import 'brand.dart';

/// Tema do app com a identidade Vila Azul (fundo claro, versão colorida):
/// fundo creme, ação em azul maré, texto em marinho, Barlow nos textos e
/// Zilla Slab nos títulos. As cores das pranchas (páginas e botões) são do
/// conteúdo e não mudam com o tema.
class AppTheme {
  static ThemeData get light {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: VilaAzul.mare,
          brightness: Brightness.light,
        ).copyWith(
          primary: VilaAzul.mare,
          onPrimary: Colors.white,
          primaryContainer: VilaAzul.nevoaClaro,
          onPrimaryContainer: VilaAzul.marinho,
          secondary: VilaAzul.terracotaTexto,
          onSecondary: Colors.white,
          secondaryContainer: VilaAzul.argilaClaro,
          onSecondaryContainer: VilaAzul.terracotaEscuro,
          tertiary: VilaAzul.oliva,
          onTertiary: Colors.white,
          tertiaryContainer: VilaAzul.olivaClaro,
          surface: VilaAzul.superficie,
          onSurface: VilaAzul.marinho,
          onSurfaceVariant: VilaAzul.texto2,
          surfaceContainerLowest: Colors.white,
          surfaceContainerLow: VilaAzul.superficie,
          surfaceContainer: VilaAzul.creme,
          surfaceContainerHigh: VilaAzul.superficieTopo,
          surfaceContainerHighest: VilaAzul.trilho,
          outline: VilaAzul.bordaCampo,
          outlineVariant: VilaAzul.borda,
        );

    final base = ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      fontFamily: VilaAzul.fonteTexto,
    );
    final titles = base.textTheme.apply(
      fontFamily: VilaAzul.fonteTitulo,
      bodyColor: VilaAzul.marinho,
      displayColor: VilaAzul.marinho,
    );

    // Barlow já é estreita: sem o espaçamento extra que o Material põe no
    // texto corrido (o portal também usa espaçamento normal)
    TextStyle? tight(TextStyle? style) => style?.copyWith(letterSpacing: 0);

    return base.copyWith(
      scaffoldBackgroundColor: VilaAzul.creme,
      textTheme: base.textTheme
          .apply(bodyColor: VilaAzul.marinho, displayColor: VilaAzul.marinho)
          .copyWith(
            displayLarge: titles.displayLarge,
            displayMedium: titles.displayMedium,
            displaySmall: titles.displaySmall,
            headlineLarge: titles.headlineLarge,
            headlineMedium: titles.headlineMedium,
            headlineSmall: titles.headlineSmall,
            titleLarge: titles.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            bodyLarge: tight(base.textTheme.bodyLarge),
            bodyMedium: tight(base.textTheme.bodyMedium),
            bodySmall: tight(base.textTheme.bodySmall),
            labelLarge: tight(base.textTheme.labelLarge),
            labelMedium: tight(base.textTheme.labelMedium),
            labelSmall: tight(base.textTheme.labelSmall),
          )
          .apply(bodyColor: VilaAzul.marinho, displayColor: VilaAzul.marinho),
      dividerColor: VilaAzul.borda,
      // Botões grandes — acessibilidade para toque
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(64, 64),
          padding: const EdgeInsets.all(12),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: VilaAzul.superficie,
        surfaceTintColor: Colors.transparent,
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: VilaAzul.superficie,
        surfaceTintColor: Colors.transparent,
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: VilaAzul.marinho,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
