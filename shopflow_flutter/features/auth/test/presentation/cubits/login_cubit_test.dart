import 'package:bloc_test/bloc_test.dart';
import 'package:feature_auth/src/domain/usecases/auth_usecases.dart';
import 'package:feature_auth/src/presentation/cubits/login_cubit.dart';
import 'package:feature_auth/src/presentation/cubits/login_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shopflow_core/shopflow_core.dart';

class _MockSignInWithEmail extends Mock implements SignInWithEmail {}

class _MockSignInWithGoogle extends Mock implements SignInWithGoogle {}

class _MockSendPasswordReset extends Mock implements SendPasswordReset {}

void main() {
  late _MockSignInWithEmail signInWithEmail;
  late _MockSignInWithGoogle signInWithGoogle;
  late _MockSendPasswordReset sendPasswordReset;

  setUpAll(() {
    registerFallbackValue(const EmailCredentials(email: '', password: ''));
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    signInWithEmail = _MockSignInWithEmail();
    signInWithGoogle = _MockSignInWithGoogle();
    sendPasswordReset = _MockSendPasswordReset();
  });

  LoginCubit build() => LoginCubit(
    signInWithEmailUseCase: signInWithEmail,
    signInWithGoogleUseCase: signInWithGoogle,
    sendPasswordResetUseCase: sendPasswordReset,
  );

  blocTest<LoginCubit, LoginState>(
    'login por e-mail com sucesso',
    setUp: () =>
        when(() => signInWithEmail(any()))
            .thenAnswer((_) async => const Right(unit)),
    build: build,
    act: (cubit) => cubit.signInWithEmail(email: 'a@b.com', password: '123'),
    expect: () => const [LoginInProgress(LoginAction.email), LoginSucceeded()],
    verify: (_) => verify(
      () => signInWithEmail(
        const EmailCredentials(email: 'a@b.com', password: '123'),
      ),
    ).called(1),
  );

  blocTest<LoginCubit, LoginState>(
    'login por e-mail com falha exibe a mensagem',
    setUp: () => when(() => signInWithEmail(any())).thenAnswer(
      (_) async => const Left(AuthFailure('E-mail ou senha incorretos.')),
    ),
    build: build,
    act: (cubit) => cubit.signInWithEmail(email: 'a@b.com', password: 'x'),
    expect: () => const [
      LoginInProgress(LoginAction.email),
      LoginFailed('E-mail ou senha incorretos.'),
    ],
  );

  blocTest<LoginCubit, LoginState>(
    'fechar o pop-up do Google volta ao estado inicial, sem erro',
    setUp: () =>
        when(() => signInWithGoogle(any()))
            .thenAnswer((_) async => const Left(CancelledFailure())),
    build: build,
    act: (cubit) => cubit.signInWithGoogle(),
    expect: () => const [LoginInProgress(LoginAction.google), LoginIdle()],
  );

  blocTest<LoginCubit, LoginState>(
    'redefinição de senha informa o e-mail',
    setUp: () =>
        when(() => sendPasswordReset(any()))
            .thenAnswer((_) async => const Right(unit)),
    build: build,
    act: (cubit) => cubit.sendPasswordReset(' a@b.com '),
    expect: () => const [
      LoginInProgress(LoginAction.passwordReset),
      LoginPasswordResetSent('a@b.com'),
    ],
  );

  blocTest<LoginCubit, LoginState>(
    'ignora novos cliques enquanto uma ação está em andamento',
    seed: () => const LoginInProgress(LoginAction.google),
    build: build,
    act: (cubit) => cubit.signInWithEmail(email: 'a@b.com', password: '1'),
    expect: () => const <LoginState>[],
  );
}
