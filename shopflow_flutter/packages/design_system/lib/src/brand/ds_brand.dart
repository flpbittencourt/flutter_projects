import 'package:material_ui/material_ui.dart';

/// Identidade visual de um *tenant* / *flavor* (conceito whitelabel).
///
/// Uma marca declara apenas as **cores-semente**; todo o resto (tokens
/// semânticos, [ColorScheme], temas de componentes) é derivado delas pelo
/// `DsTheme`. Criar um tema novo = declarar uma nova [DsBrand]; nenhum
/// componente precisa mudar.
@immutable
class DsBrand {
  const DsBrand({
    required this.id,
    required this.name,
    required this.description,
    required this.primary,
    required this.accent,
    this.priceFromAccent = false,
  });

  /// Identificador estável (usado em `--dart-define` e persistência).
  final String id;
  final String name;
  final String description;

  /// Semente da cor principal (botões, links, seleção).
  final Color primary;

  /// Semente da cor de destaque (promoções, badges, CTA secundário).
  final Color accent;

  /// Se `true`, preços usam a cor de destaque em vez da principal.
  final bool priceFromAccent;

  @override
  bool operator ==(Object other) => other is DsBrand && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'DsBrand($id)';
}
