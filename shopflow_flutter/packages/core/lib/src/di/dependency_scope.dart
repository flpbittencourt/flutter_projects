import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';

/// Vincula um escopo do get_it ao ciclo de vida de uma subárvore de widgets.
///
/// Ao montar, cria o escopo [name] e executa [register]. Ao desmontar,
/// descarta o escopo e chama o `dispose` de tudo que foi registrado nele.
/// Ideal para dependências de um fluxo (ex.: checkout) que não devem
/// sobreviver depois que o usuário sai dele.
class DependencyScope extends StatefulWidget {
  const DependencyScope({
    required this.name,
    required this.register,
    required this.child,
    this.getIt,
    super.key,
  });

  final String name;
  final void Function(GetIt di) register;
  final Widget child;

  /// Container usado (padrão: `GetIt.instance`). Útil em testes.
  final GetIt? getIt;

  @override
  State<DependencyScope> createState() => _DependencyScopeState();
}

class _DependencyScopeState extends State<DependencyScope> {
  late final GetIt _di = widget.getIt ?? GetIt.instance;

  @override
  void initState() {
    super.initState();
    _di.pushNewScope(scopeName: widget.name, init: widget.register);
  }

  @override
  void dispose() {
    unawaited(_di.dropScope(widget.name));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
