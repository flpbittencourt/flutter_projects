import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopflow_design_system/shopflow_design_system.dart';

import 'theme/theme_cubit.dart';

class ShopFlowApp extends StatelessWidget {
  const ShopFlowApp({
    required this.router,
    required this.themeCubit,
    super.key,
  });

  final GoRouter router;
  final ThemeCubit themeCubit;

  @override
  Widget build(BuildContext context) => BlocProvider.value(
    value: themeCubit,
    child: BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, state) => MaterialApp.router(
        title: 'ShopFlow',
        debugShowCheckedModeBanner: false,
        // Ao trocar de marca, o MaterialApp anima a transição: os
        // `DsColorTokens.lerp` interpolam as cores semânticas.
        theme: DsTheme.light(state.brand),
        darkTheme: DsTheme.dark(state.brand),
        routerConfig: router,
      ),
    ),
  );
}
