import 'package:material_ui/material_ui.dart';

import '../brand/ds_brand.dart';
import '../brand/ds_brands.dart';
import '../tokens/ds_color_tokens.dart';
import '../tokens/ds_radius.dart';
import '../tokens/ds_spacing.dart';

/// **Camada 3 — Tokens de componente.**
///
/// Constrói o [ThemeData] de uma [DsBrand]: mapeia os tokens semânticos no
/// [ColorScheme] e nos temas de cada componente (botões, cards, chips,
/// inputs). Os widgets do Design System só leem o tema; por isso trocar de
/// marca não exige alterar nenhum componente.
abstract final class DsTheme {
  static ThemeData light([DsBrand brand = DsBrands.base]) =>
      fromBrand(brand, Brightness.light);

  static ThemeData dark([DsBrand brand = DsBrands.base]) =>
      fromBrand(brand, Brightness.dark);

  static ThemeData fromBrand(DsBrand brand, Brightness brightness) {
    final tokens = DsColorTokens.fromBrand(brand, brightness);
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: brand.primary,
          brightness: brightness,
          dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
        ).copyWith(
          tertiary: tokens.accent,
          onTertiary: tokens.onAccent,
          error: tokens.danger,
        );

    return ThemeData(
      colorScheme: colorScheme,
      extensions: [tokens],
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: DsRadius.mdAll,
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: tokens.accent,
        labelStyle: TextStyle(color: tokens.onAccent),
        side: BorderSide.none,
      ),
      filledButtonTheme: FilledButtonThemeData(style: _buttonStyle()),
      outlinedButtonTheme: OutlinedButtonThemeData(style: _buttonStyle()),
      textButtonTheme: TextButtonThemeData(style: _buttonStyle()),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: DsRadius.smAll),
      ),
    );
  }

  static ButtonStyle _buttonStyle() => const ButtonStyle(
    minimumSize: WidgetStatePropertyAll(Size(64, 48)),
    padding: WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: DsSpacing.lg),
    ),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: DsRadius.smAll),
    ),
  );
}

/// Atalho para ler os tokens semânticos da marca ativa.
extension DsThemeContext on BuildContext {
  DsColorTokens get dsColors {
    final theme = Theme.of(this);
    return theme.extension<DsColorTokens>() ??
        DsColorTokens.fromBrand(DsBrands.base, theme.brightness);
  }
}
