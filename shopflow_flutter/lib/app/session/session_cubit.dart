import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopflow_core/shopflow_core.dart';

/// Estado da sessão, do ponto de vista do app shell.
sealed class SessionState extends Equatable {
  const SessionState();

  /// `false` enquanto o provedor de identidade ainda restaura a sessão.
  bool get isResolved => this is! SessionUnknown;

  /// Forma de login da sessão ativa (`null` se não houver sessão).
  SignInMethod? get method => null;

  @override
  List<Object?> get props => [];
}

/// O Firebase ainda não informou se há sessão (início do app / F5).
final class SessionUnknown extends SessionState {
  const SessionUnknown();
}

final class SessionSignedOut extends SessionState {
  const SessionSignedOut();
}

final class SessionSignedIn extends SessionState {
  const SessionSignedIn(this.signInMethod);

  final SignInMethod signInMethod;

  @override
  SignInMethod get method => signInMethod;

  @override
  List<Object?> get props => [signInMethod];
}

/// Dono único da assinatura ao [SignInMethodSource].
///
/// Começa em [SessionUnknown] e passa a resolvido no primeiro evento. Sem
/// fonte registrada (app sem a feature de auth), já nasce deslogado.
///
/// Provedores não suportados chegam como `null` e são tratados como
/// [SessionSignedOut].
final class SessionCubit extends Cubit<SessionState> {
  SessionCubit({SignInMethodSource? source})
    : super(
        source == null ? const SessionSignedOut() : const SessionUnknown(),
      ) {
    _subscription = source?.watch().listen(
      (method) => emit(
        method == null ? const SessionSignedOut() : SessionSignedIn(method),
      ),
      // Falha inesperada do provedor: não deixa o app preso na splash.
      onError: (Object _) => emit(const SessionSignedOut()),
    );
  }

  StreamSubscription<SignInMethod?>? _subscription;

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
