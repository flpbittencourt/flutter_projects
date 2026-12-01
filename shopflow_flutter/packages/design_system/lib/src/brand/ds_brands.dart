import '../tokens/ds_palette.dart';
import 'ds_brand.dart';

/// Catálogo de marcas (temas) disponíveis.
///
/// [base] é o tema genérico, usado antes do login. As demais são opções
/// para as sessões por e-mail/senha e por Google — a escolha de qual marca
/// vale para cada forma de login fica no app shell
/// (`lib/app/theme/theme_config.dart`).
abstract final class DsBrands {
  static const base = DsBrand(
    id: 'base',
    name: 'ShopFlow Base',
    description: 'Neutro e genérico. Tema padrão antes do login.',
    primary: DsPalette.indigo600,
    accent: DsPalette.slate500,
  );

  static const oceano = DsBrand(
    id: 'oceano',
    name: 'Oceano',
    description: 'Azul profundo + laranja. Confiança e clareza corporativa.',
    primary: DsPalette.sky700,
    accent: DsPalette.orange500,
    priceFromAccent: true,
  );

  static const esmeralda = DsBrand(
    id: 'esmeralda',
    name: 'Esmeralda',
    description: 'Verde + âmbar. Fresco, sustentável, mercado/hortifrúti.',
    primary: DsPalette.emerald700,
    accent: DsPalette.amber500,
  );

  static const rubi = DsBrand(
    id: 'rubi',
    name: 'Rubi',
    description: 'Vermelho + ciano. Varejo promocional, energia e urgência.',
    primary: DsPalette.rose700,
    accent: DsPalette.cyan500,
  );

  static const ametista = DsBrand(
    id: 'ametista',
    name: 'Ametista',
    description: 'Violeta + rosa. Moderno, jovem, moda e lifestyle.',
    primary: DsPalette.violet600,
    accent: DsPalette.pink500,
  );

  static const grafite = DsBrand(
    id: 'grafite',
    name: 'Grafite & Âmbar',
    description: 'Grafite + âmbar. Sóbrio e premium.',
    primary: DsPalette.slate800,
    accent: DsPalette.amber600,
    priceFromAccent: true,
  );

  static const List<DsBrand> all = [
    base,
    oceano,
    esmeralda,
    rubi,
    ametista,
    grafite,
  ];

  /// Busca por [DsBrand.id]; cai no [base] se o id for desconhecido.
  static DsBrand byId(String id) =>
      all.firstWhere((brand) => brand.id == id, orElse: () => base);
}
