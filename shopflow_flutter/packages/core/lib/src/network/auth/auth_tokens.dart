import 'package:equatable/equatable.dart';

/// Tokens de autenticação.
///
/// [refreshToken] é opcional porque nem todo provedor o expõe ao app:
/// num fluxo OAuth tradicional o app guarda e envia o refresh token, mas
/// provedores como o Firebase gerenciam a renovação internamente.
final class AuthTokens extends Equatable {
  const AuthTokens({required this.accessToken, this.refreshToken});

  final String accessToken;
  final String? refreshToken;

  @override
  List<Object?> get props => [accessToken, refreshToken];
}
