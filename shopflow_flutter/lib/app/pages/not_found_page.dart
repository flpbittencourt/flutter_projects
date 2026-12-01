import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopflow_design_system/shopflow_design_system.dart';

class NotFoundPage extends StatelessWidget {
  const NotFoundPage({required this.location, super.key});

  final String location;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DsFeedbackView(
      icon: Icons.explore_off_outlined,
      title: 'Página não encontrada',
      message: location,
      actionLabel: 'Ir para o início',
      onAction: () => context.go('/'),
    ),
  );
}
