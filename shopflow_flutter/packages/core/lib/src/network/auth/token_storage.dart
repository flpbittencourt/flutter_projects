import 'auth_tokens.dart';

/// Abstração do armazenamento de tokens (DIP): a infraestrutura de rede não
/// sabe se os tokens ficam em memória, no localStorage ou num secure storage.
abstract interface class TokenStorage {
  Future<AuthTokens?> read();
  Future<void> save(AuthTokens tokens);
  Future<void> clear();
}

/// Implementação em memória, suficiente enquanto não houver persistência.
final class InMemoryTokenStorage implements TokenStorage {
  AuthTokens? _tokens;

  @override
  Future<AuthTokens?> read() async => _tokens;

  @override
  Future<void> save(AuthTokens tokens) async => _tokens = tokens;

  @override
  Future<void> clear() async => _tokens = null;
}
