import 'package:firebase_auth/firebase_auth.dart';
import 'package:shopflow_core/shopflow_core.dart';

/// Implementação de [SignInMethodSource] com o Firebase Auth.
///
/// Por que `signInProvider` do ID token?
/// * `user.providerData` lista TODOS os provedores vinculados à conta: se o
///   usuário vinculou e-mail e Google, não dá para saber qual usou agora.
/// * O resultado de `signInWith...()` só existe no instante do login e se
///   perde ao recarregar a página.
/// * O ID token descreve a **sessão atual** (`'password'`, `'google.com'`)
///   e é persistido pelo Firebase, então sobrevive ao F5.
final class FirebaseSignInMethodSource implements SignInMethodSource {
  FirebaseSignInMethodSource(this._auth);

  final FirebaseAuth _auth;

  /// `idTokenChanges` emite no login, no logout, na restauração da sessão
  /// e a cada renovação do token (~1h). O `distinct` evita reemitir o mesmo
  /// método (e reconstruir o tema) a cada renovação.
  @override
  Stream<SignInMethod?> watch() =>
      _auth.idTokenChanges().asyncMap(_methodOf).distinct();

  Future<SignInMethod?> _methodOf(User? user) async {
    if (user == null) return null;
    try {
      final token = await user.getIdTokenResult();
      return SignInMethod.fromFirebaseProviderId(token.signInProvider ?? '');
    } on FirebaseAuthException {
      // Sem acesso ao token (ex.: falha de rede). Se a conta tem um único
      // provedor, ele é necessariamente o da sessão; senão não há como
      // saber e o app permanece no tema base.
      final providers = user.providerData;
      return providers.length == 1
          ? SignInMethod.fromFirebaseProviderId(providers.single.providerId)
          : null;
    }
  }
}
