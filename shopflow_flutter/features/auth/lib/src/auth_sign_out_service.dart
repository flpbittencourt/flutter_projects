import 'package:shopflow_core/shopflow_core.dart';

import 'domain/usecases/auth_usecases.dart';

/// Adapta o caso de uso [SignOut] ao contrato do core [SignOutService],
/// usado pelo app shell no botão "Sair".
final class AuthSignOutService implements SignOutService {
  AuthSignOutService(this._signOut);

  final SignOut _signOut;

  @override
  Future<void> signOut() async {
    await _signOut(const NoParams());
  }
}
