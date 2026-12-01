import 'dart:async';

import 'package:feature_auth/src/data/datasources/firebase_sign_in_method_source.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shopflow_core/shopflow_core.dart';

class _MockAuth extends Mock implements FirebaseAuth {}

class _MockUser extends Mock implements User {}

class _MockToken extends Mock implements IdTokenResult {}

class _MockUserInfo extends Mock implements UserInfo {
  void stubProvider(String id) => when(() => providerId).thenReturn(id);
}

void main() {
  late _MockAuth auth;
  late StreamController<User?> tokenChanges;
  late FirebaseSignInMethodSource source;

  setUp(() {
    auth = _MockAuth();
    tokenChanges = StreamController<User?>();
    when(auth.idTokenChanges).thenAnswer((_) => tokenChanges.stream);
    source = FirebaseSignInMethodSource(auth);
  });

  tearDown(() => tokenChanges.close());

  User userWithProvider(String? provider) {
    final token = _MockToken();
    when(() => token.signInProvider).thenReturn(provider);
    final user = _MockUser();
    when(user.getIdTokenResult).thenAnswer((_) async => token);
    return user;
  }

  test('converte o signInProvider do token em SignInMethod', () {
    expect(
      source.watch(),
      emitsInOrder([
        null,
        SignInMethod.emailPassword,
        SignInMethod.google,
        null,
      ]),
    );

    tokenChanges
      ..add(null) // sessão restaurada: deslogado
      ..add(userWithProvider('password'))
      ..add(userWithProvider('google.com'))
      ..add(null); // logout
  });

  test('não reemite o mesmo método na renovação do token', () async {
    final emitted = <SignInMethod?>[];
    final sub = source.watch().listen(emitted.add);

    tokenChanges
      ..add(userWithProvider('google.com'))
      ..add(userWithProvider('google.com'));
    await pumpEventQueue();

    expect(emitted, [SignInMethod.google]);
    await sub.cancel();
  });

  test('provedor não suportado vira null (tema base)', () {
    expect(source.watch(), emits(isNull));
    tokenChanges.add(userWithProvider('github.com'));
  });

  group('sem acesso ao token', () {
    User failingUser(List<String> providers) {
      // Monta a lista ANTES de stubar o usuário: o mocktail não permite
      // um `when` dentro de outro.
      final infos = [
        for (final id in providers) _MockUserInfo()..stubProvider(id),
      ];
      final user = _MockUser();
      when(user.getIdTokenResult)
          .thenThrow(FirebaseAuthException(code: 'network-request-failed'));
      when(() => user.providerData).thenReturn(infos);
      return user;
    }

    test('usa o provedor quando a conta tem apenas um', () {
      expect(source.watch(), emits(SignInMethod.google));
      tokenChanges.add(failingUser(['google.com']));
    });

    test('emite null quando a conta tem vários provedores', () {
      expect(source.watch(), emits(isNull));
      tokenChanges.add(failingUser(['password', 'google.com']));
    });
  });
}
