import 'package:feature_auth/feature_auth.dart';
import 'package:shopflow_core/shopflow_core.dart';

/// Microfrontends plugados ao app shell.
///
/// Para adicionar uma feature, basta incluir o módulo dela aqui
/// (ex.: `CatalogModule()`). A ordem define a ordem das abas.
/// Veja `features/README.md`.
const List<FeatureModule> appModules = [AuthModule()];
