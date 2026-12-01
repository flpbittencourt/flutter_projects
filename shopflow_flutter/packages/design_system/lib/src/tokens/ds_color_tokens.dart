import 'package:material_ui/material_ui.dart';

import '../brand/ds_brand.dart';
import 'ds_palette.dart';

/// **Camada 2 — Tokens semânticos (sistema).**
///
/// Descrevem a *intenção* ("cor da marca", "cor de preço", "sucesso") e não
/// o valor. Cada marca produz o seu conjunto, para claro e escuro.
///
/// É um [ThemeExtension]: viaja dentro do [ThemeData] e é interpolado
/// ([lerp]) quando o tema muda, gerando uma transição animada ao trocar de
/// marca (ex.: logo após o login).
///
/// Leitura nos widgets: `context.dsColors.price`.
@immutable
class DsColorTokens extends ThemeExtension<DsColorTokens> {
  const DsColorTokens({
    required this.brand,
    required this.onBrand,
    required this.brandContainer,
    required this.onBrandContainer,
    required this.accent,
    required this.onAccent,
    required this.price,
    required this.success,
    required this.warning,
    required this.danger,
    required this.info,
  });

  /// Deriva os tokens de uma [DsBrand] com o algoritmo de cor do Material 3
  /// (HCT). A variante `fidelity` mantém os tons próximos das cores
  /// originais da marca — essencial em apps whitelabel.
  factory DsColorTokens.fromBrand(DsBrand brand, Brightness brightness) {
    final primary = ColorScheme.fromSeed(
      seedColor: brand.primary,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
    );
    final accent = ColorScheme.fromSeed(
      seedColor: brand.accent,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
    );
    final isLight = brightness == Brightness.light;
    return DsColorTokens(
      brand: primary.primary,
      onBrand: primary.onPrimary,
      brandContainer: primary.primaryContainer,
      onBrandContainer: primary.onPrimaryContainer,
      accent: accent.primary,
      onAccent: accent.onPrimary,
      price: brand.priceFromAccent ? accent.primary : primary.primary,
      success: isLight ? DsPalette.green600 : DsPalette.green400,
      warning: isLight ? DsPalette.yellow500 : DsPalette.yellow300,
      danger: isLight ? DsPalette.red600 : DsPalette.red400,
      info: isLight ? DsPalette.blue600 : DsPalette.blue400,
    );
  }

  final Color brand;
  final Color onBrand;
  final Color brandContainer;
  final Color onBrandContainer;
  final Color accent;
  final Color onAccent;

  /// Cor de destaque para preços na vitrine.
  final Color price;
  final Color success;
  final Color warning;
  final Color danger;
  final Color info;

  @override
  DsColorTokens copyWith({
    Color? brand,
    Color? onBrand,
    Color? brandContainer,
    Color? onBrandContainer,
    Color? accent,
    Color? onAccent,
    Color? price,
    Color? success,
    Color? warning,
    Color? danger,
    Color? info,
  }) => DsColorTokens(
    brand: brand ?? this.brand,
    onBrand: onBrand ?? this.onBrand,
    brandContainer: brandContainer ?? this.brandContainer,
    onBrandContainer: onBrandContainer ?? this.onBrandContainer,
    accent: accent ?? this.accent,
    onAccent: onAccent ?? this.onAccent,
    price: price ?? this.price,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    danger: danger ?? this.danger,
    info: info ?? this.info,
  );

  @override
  DsColorTokens lerp(covariant DsColorTokens? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return DsColorTokens(
      brand: mix(brand, other.brand),
      onBrand: mix(onBrand, other.onBrand),
      brandContainer: mix(brandContainer, other.brandContainer),
      onBrandContainer: mix(onBrandContainer, other.onBrandContainer),
      accent: mix(accent, other.accent),
      onAccent: mix(onAccent, other.onAccent),
      price: mix(price, other.price),
      success: mix(success, other.success),
      warning: mix(warning, other.warning),
      danger: mix(danger, other.danger),
      info: mix(info, other.info),
    );
  }
}
