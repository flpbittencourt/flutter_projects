import 'package:shopflow_core/shopflow_core.dart';
import 'package:shopflow_design_system/shopflow_design_system.dart';

/// Configuração whitelabel/multi-tenant de temas.
///
/// **Regra whitelabel:** a ÚNICA diferença entre as sessões é a marca de
/// cor. Telas, componentes, rotas e regras de negócio são idênticos para
/// todos; nenhuma feature deve ramificar a UI pela forma de login.
///
/// * Antes do login → [base] (ShopFlow Base)
/// * E-mail e senha → [emailPassword] (tema X: Ametista)
/// * Google → [google] (tema Y: Oceano)
///
/// Duas camadas de escolha:
/// 1. **Build (flavor):** cada valor pode ser sobrescrito com
///    `--dart-define`, gerando builds com identidades diferentes sem mudar
///    código. Na web o Flutter não suporta `--flavor`, então `dart-define`
///    é o mecanismo de flavor. Ex.:
///    `flutter run -d chrome --dart-define=SHOPFLOW_THEME_GOOGLE=rubi`
/// 2. **Runtime (tenant):** a marca efetiva é resolvida pela forma de login
///    da sessão em [brandFor].
final class ThemeConfig {
  const ThemeConfig({
    required this.base,
    required this.emailPassword,
    required this.google,
  });

  factory ThemeConfig.fromEnvironment() => ThemeConfig(
    base: DsBrands.byId(
      const String.fromEnvironment('SHOPFLOW_THEME_BASE', defaultValue: 'base'),
    ),
    emailPassword: DsBrands.byId(
      const String.fromEnvironment(
        'SHOPFLOW_THEME_EMAIL',
        defaultValue: 'ametista', // tema X
      ),
    ),
    google: DsBrands.byId(
      const String.fromEnvironment(
        'SHOPFLOW_THEME_GOOGLE',
        defaultValue: 'oceano', // tema Y
      ),
    ),
  );

  /// Tema genérico, usado antes do login.
  final DsBrand base;

  /// Tema X: sessões por e-mail e senha.
  final DsBrand emailPassword;

  /// Tema Y: sessões pelo botão do Google.
  final DsBrand google;

  DsBrand brandFor(SignInMethod? method) => switch (method) {
    null => base,
    SignInMethod.emailPassword => emailPassword,
    SignInMethod.google => google,
  };
}
