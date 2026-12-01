import 'ds_palette.dart';

/// Cores fixas, iguais em todas as marcas (ex.: assets estáticos).
///
/// Para UI, prefira `context.dsColors` (`DsColorTokens`), que acompanha a
/// marca ativa e o modo claro/escuro.
abstract final class DsColors {
  static const brand = DsPalette.indigo600;
  static const success = DsPalette.green600;
  static const warning = DsPalette.yellow500;
  static const danger = DsPalette.red600;
}
