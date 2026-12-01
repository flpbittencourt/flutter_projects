import 'auth_tokens.dart';

/// Renova a sessão quando o servidor responde `401`.
///
/// Recebe os tokens atuais completos para que cada implementação use o que
/// precisar: um backend OAuth envia `current.refreshToken` ao endpoint de
/// refresh; o Firebase ignora-o e chama `user.getIdToken(true)`.
/// Deve lançar uma exceção quando a renovação falhar.
abstract interface class TokenRefresher {
  Future<AuthTokens> refresh(AuthTokens current);
}
