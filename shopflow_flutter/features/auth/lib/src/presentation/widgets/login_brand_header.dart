import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopflow_design_system/shopflow_design_system.dart';

/// Cabeçalho da tela de login: logo do ShopFlow e o nome da aplicação.
///
/// Fica acima do formulário, fora do cartão. As cores da marca são fixas
/// (identidade do ShopFlow) e não vêm do tema whitelabel; só o "Shop" e o
/// fundo da logo se adaptam ao tema claro/escuro para manter o contraste.
class LoginBrandHeader extends StatelessWidget {
  const LoginBrandHeader({super.key});

  /// Caminho do asset (declarado no `pubspec.yaml` do app).
  static const logoAsset = 'assets/images/shop-flow-logo.svg';

  /// Tamanho da logo, em px.
  static const logoSize = 128.0;

  /// Verde do "Flow".
  static const flowColor = Color(0xFF74B816);

  /// Espaço entre a logo e o nome.
  static const gap = 8.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final style = theme.textTheme.displaySmall?.copyWith(
      fontWeight: FontWeight.w700,
    );

    return Semantics(
      container: true,
      label: 'ShopFlow',
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Tema escuro: fundo branco atrás da logo (o azul some no escuro).
            DecoratedBox(
              key: const Key('login_logo_background'),
              decoration: BoxDecoration(
                color: isDark ? Colors.white : null,
                borderRadius: BorderRadius.circular(DsSpacing.md),
              ),
              child: Padding(
                padding: EdgeInsets.all(isDark ? DsSpacing.sm : 0),
                child: SvgPicture.asset(
                  logoAsset,
                  width: logoSize,
                  height: logoSize,
                  // Se o asset falhar, o login continua utilizável.
                  errorBuilder: (_, _, _) => const SizedBox.square(
                    dimension: logoSize,
                    child: Icon(Icons.shopping_bag_outlined, size: logoSize),
                  ),
                ),
              ),
            ),
            const SizedBox(height: gap),
            Text.rich(
              TextSpan(
                style: style,
                children: [
                  TextSpan(
                    text: 'Shop',
                    style: TextStyle(
                      color: isDark
                          ? Colors.white
                          : theme.colorScheme.onSurface,
                    ),
                  ),
                  const TextSpan(
                    text: 'Flow',
                    style: TextStyle(color: flowColor),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
