import 'package:material_ui/material_ui.dart';
import 'package:shopflow_design_system/shopflow_design_system.dart';

/// Exibida enquanto o Firebase restaura a sessão (abertura do app / F5).
///
/// Evita que a primeira tela apareça no tema base e "pisque" para o tema da
/// sessão logo em seguida.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Semantics(label: 'Carregando ShopFlow', child: const DsLoading()),
  );
}
