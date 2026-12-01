import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopflow_core/shopflow_core.dart';
import 'package:shopflow_flutter/app/session/session_cubit.dart';

import '../../helpers/fake_sign_in_method_source.dart';

void main() {
  late FakeSignInMethodSource source;

  setUp(() => source = FakeSignInMethodSource());
  tearDown(() => source.close());

  test('sem fonte de auth, já nasce deslogado (resolvido)', () {
    final cubit = SessionCubit();
    expect(cubit.state, const SessionSignedOut());
    expect(cubit.state.isResolved, isTrue);
  });

  test('com fonte, começa desconhecido até o primeiro evento', () {
    final cubit = SessionCubit(source: source);
    expect(cubit.state, const SessionUnknown());
    expect(cubit.state.isResolved, isFalse);
  });

  blocTest<SessionCubit, SessionState>(
    'acompanha login, troca de método e logout',
    build: () => SessionCubit(source: source),
    act: (_) => source
      ..emit(null)
      ..emit(SignInMethod.emailPassword)
      ..emit(null)
      ..emit(SignInMethod.google),
    expect: () => const [
      SessionSignedOut(),
      SessionSignedIn(SignInMethod.emailPassword),
      SessionSignedOut(),
      SessionSignedIn(SignInMethod.google),
    ],
  );

  blocTest<SessionCubit, SessionState>(
    'erro do provedor não prende o app na splash',
    build: () => SessionCubit(source: source),
    act: (_) => source.fail(),
    expect: () => const [SessionSignedOut()],
  );
}
