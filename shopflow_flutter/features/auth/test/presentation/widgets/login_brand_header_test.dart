import 'package:feature_auth/src/presentation/widgets/login_brand_header.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopflow_design_system/shopflow_design_system.dart';

/// Entrega um SVG mínimo no lugar do asset do app (que não está no pacote).
class _SvgBundle extends CachingAssetBundle {
  static const _svg =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 10 10">'
      '<rect width="10" height="10"/></svg>';

  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(Uint8List.fromList(_svg.codeUnits));
}

void main() {
  Future<void> pump(WidgetTester tester, ThemeData theme) => tester.pumpWidget(
    DefaultAssetBundle(
      bundle: _SvgBundle(),
      child: MaterialApp(
        theme: theme,
        home: const Scaffold(body: Center(child: LoginBrandHeader())),
      ),
    ),
  );

  final background = find.byKey(const Key('login_logo_background'));

  List<TextSpan> spans(WidgetTester tester) {
    final rich = tester.widget<RichText>(
      find.descendant(
        of: find.byType(LoginBrandHeader),
        matching: find.byType(RichText),
      ),
    );
    // O Text embrulha o nosso TextSpan num span raiz com o estilo padrão.
    final root = (rich.text as TextSpan).children!.single as TextSpan;
    return root.children!.cast<TextSpan>();
  }

  Color? bg(WidgetTester tester) =>
      (tester.widget<DecoratedBox>(background).decoration as BoxDecoration)
          .color;

  testWidgets('mostra a logo SVG e, 8 px abaixo, o nome ShopFlow', (
    tester,
  ) async {
    await pump(tester, DsTheme.light());
    await tester.pumpAndSettle();

    expect(find.byType(SvgPicture), findsOneWidget);
    final logoBottom = tester.getBottomLeft(find.byType(SvgPicture)).dy;
    final textTop = tester.getTopLeft(find.byType(RichText).last).dy;
    expect(textTop - logoBottom, greaterThanOrEqualTo(LoginBrandHeader.gap));
    expect(
      tester.getCenter(find.byType(SvgPicture)).dx,
      tester.getCenter(find.byType(RichText).last).dx,
    );
  });

  testWidgets('tema claro: sem fundo na logo e "Shop" na cor do texto', (
    tester,
  ) async {
    final theme = DsTheme.light();
    await pump(tester, theme);

    expect(bg(tester), isNull);
    final [shop, flow] = spans(tester);
    expect(shop.text, 'Shop');
    expect(shop.style?.color, theme.colorScheme.onSurface);
    expect(flow.text, 'Flow');
    expect(flow.style?.color, const Color(0xFF74B816));
  });

  testWidgets('tema escuro: fundo branco na logo e "Shop" branco', (
    tester,
  ) async {
    await pump(tester, DsTheme.dark());

    expect(bg(tester), Colors.white);
    final [shop, flow] = spans(tester);
    expect(shop.style?.color, Colors.white);
    expect(flow.style?.color, const Color(0xFF74B816));
  });
}
