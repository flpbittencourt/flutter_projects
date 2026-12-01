import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shopflow_core/shopflow_core.dart';

class _CheckoutSession {
  bool disposed = false;
}

void main() {
  testWidgets('cria o escopo ao montar e descarta ao desmontar', (
    tester,
  ) async {
    final di = GetIt.asNewInstance();
    final session = _CheckoutSession();

    await tester.pumpWidget(
      DependencyScope(
        name: 'checkout',
        getIt: di,
        register: (di) => di.registerSingleton<_CheckoutSession>(
          session,
          dispose: (s) => s.disposed = true,
        ),
        child: const SizedBox(),
      ),
    );

    expect(di.hasScope('checkout'), isTrue);
    expect(di<_CheckoutSession>(), same(session));

    await tester.pumpWidget(const SizedBox());
    await tester.pump();

    expect(di.hasScope('checkout'), isFalse);
    expect(di.isRegistered<_CheckoutSession>(), isFalse);
    expect(session.disposed, isTrue);
  });
}
