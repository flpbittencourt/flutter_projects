import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopflow_design_system/shopflow_design_system.dart';

void main() {
  test('todas as marcas geram tema claro e escuro com tokens', () {
    for (final brand in DsBrands.all) {
      for (final brightness in Brightness.values) {
        final theme = DsTheme.fromBrand(brand, brightness);
        expect(theme.brightness, brightness, reason: brand.id);
        expect(theme.extension<DsColorTokens>(), isNotNull, reason: brand.id);
      }
    }
  });

  test('byId cai no tema base para ids desconhecidos', () {
    expect(DsBrands.byId('oceano'), DsBrands.oceano);
    expect(DsBrands.byId('inexistente'), DsBrands.base);
  });

  test('lerp interpola os tokens entre duas marcas', () {
    final a = DsColorTokens.fromBrand(DsBrands.oceano, Brightness.light);
    final b = DsColorTokens.fromBrand(DsBrands.rubi, Brightness.light);
    expect(a.lerp(b, 0).brand, a.brand);
    expect(a.lerp(b, 1).brand, b.brand);
  });

  testWidgets('context.dsColors lê a marca ativa', (tester) async {
    late DsColorTokens tokens;
    await tester.pumpWidget(
      MaterialApp(
        theme: DsTheme.light(DsBrands.esmeralda),
        home: Builder(
          builder: (context) {
            tokens = context.dsColors;
            return const SizedBox();
          },
        ),
      ),
    );
    final expected = DsColorTokens.fromBrand(
      DsBrands.esmeralda,
      Brightness.light,
    );
    expect(tokens.brand, expected.brand);
    expect(tokens.price, expected.price);
  });
}
