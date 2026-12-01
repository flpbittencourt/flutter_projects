import 'dart:async';

import 'package:shopflow_core/shopflow_core.dart';

/// Fonte controlável da forma de login (simula o Firebase nos testes).
class FakeSignInMethodSource implements SignInMethodSource {
  final _controller = StreamController<SignInMethod?>.broadcast();

  void emit(SignInMethod? method) => _controller.add(method);

  void fail() => _controller.addError(Exception('falha do provedor'));

  Future<void> close() => _controller.close();

  @override
  Stream<SignInMethod?> watch() => _controller.stream;
}
