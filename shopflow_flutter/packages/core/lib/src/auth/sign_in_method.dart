/// Forma como o usuário autenticou a sessão atual.
///
/// Contrato do *shared kernel*: o microfrontend de autenticação PRODUZ esta
/// informação e o app shell a CONSOME (ex.: para escolher o tema). Morar no
/// core evita que uma feature dependa de outra.
enum SignInMethod {
  emailPassword,
  google;

  /// Converte o `providerId` do Firebase Auth (`'password'`,
  /// `'google.com'`). Retorna `null` para provedores não suportados.
  static SignInMethod? fromFirebaseProviderId(String providerId) =>
      switch (providerId) {
        'password' => SignInMethod.emailPassword,
        'google.com' => SignInMethod.google,
        _ => null,
      };
}

/// Fonte da forma de login da sessão atual (inversão de dependência).
///
/// A futura `features/auth` implementa esta interface (ex.: observando o
/// `FirebaseAuth.authStateChanges()`) e a registra na DI. Emite `null`
/// quando não há sessão (deslogado).
abstract interface class SignInMethodSource {
  Stream<SignInMethod?> watch();
}

/// Encerra a sessão atual (implementado pela feature de auth).
///
/// Permite que o app shell ofereça "Sair" sem conhecer o provedor de
/// identidade.
abstract interface class SignOutService {
  Future<void> signOut();
}
