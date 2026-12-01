import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopflow_core/shopflow_core.dart';
import 'package:shopflow_design_system/shopflow_design_system.dart';

import '../theme/theme_cubit.dart';

/// Exibida enquanto nenhum microfrontend com navegação estiver registrado.
///
/// Mostra também com qual forma de login a sessão foi aberta e o tema
/// aplicado, além do botão "Sair" (quando a feature de auth está plugada).
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeCubit>().state;
    final di = GetIt.instance;
    final signOut = di.isRegistered<SignOutService>()
        ? di<SignOutService>()
        : null;

    final session = switch (theme.method) {
      SignInMethod.emailPassword => 'Você entrou com e-mail e senha',
      SignInMethod.google => 'Você entrou com o Google',
      null => null,
    };

    return Scaffold(
      body: DsFeedbackView(
        icon: Icons.storefront_outlined,
        title: 'Bem-vindo ao ShopFlow',
        message: session == null
            ? 'Nenhum microfrontend registrado ainda.\n'
                  'Adicione módulos em lib/app/modules.dart.'
            : '$session.\nTema aplicado: ${theme.brand.name}.',
        actionLabel: signOut == null || session == null ? null : 'Sair',
        onAction: signOut?.signOut,
      ),
    );
  }
}
