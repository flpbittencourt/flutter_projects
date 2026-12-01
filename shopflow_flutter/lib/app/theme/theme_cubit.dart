import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopflow_core/shopflow_core.dart';
import 'package:shopflow_design_system/shopflow_design_system.dart';

import 'theme_config.dart';

/// Estado do tema: a marca ativa e a forma de login que a originou.
final class ThemeState extends Equatable {
  const ThemeState({required this.brand, this.method});

  final DsBrand brand;
  final SignInMethod? method;

  @override
  List<Object?> get props => [brand, method];
}

/// Decide a marca ativa a partir da forma de login da sessão.
///
/// Recebe um stream de [SignInMethod] (no app, derivado do `SessionCubit`),
/// mas também aceita [applySignInMethod] para uso direto e em testes.
final class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit({
    required ThemeConfig config,
    Stream<SignInMethod?>? signInMethods,
  }) : _config = config,
       super(ThemeState(brand: config.base)) {
    _subscription = signInMethods?.listen(applySignInMethod);
  }

  final ThemeConfig _config;
  StreamSubscription<SignInMethod?>? _subscription;

  void applySignInMethod(SignInMethod? method) =>
      emit(ThemeState(brand: _config.brandFor(method), method: method));

  /// Volta ao tema base (ex.: no logout).
  void reset() => applySignInMethod(null);

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
