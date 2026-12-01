import 'package:material_ui/material_ui.dart';

/// Indicador de carregamento centralizado.
class DsLoading extends StatelessWidget {
  const DsLoading({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}
