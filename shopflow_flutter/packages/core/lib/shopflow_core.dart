/// Núcleo compartilhado do ShopFlow.
///
/// Concentra tudo que é transversal aos microfrontends: tratamento funcional
/// de erros, contratos de casos de uso, value objects do shared kernel,
/// infraestrutura de rede e contratos de módulos/DI.
library;

// Re-exports: as features dependem do core, e não diretamente destas libs.
// O `show` evita conflito entre o `State` do dartz e o `State` do Flutter.
export 'package:dartz/dartz.dart' show Either, Left, Right, Unit, unit;
export 'package:equatable/equatable.dart';

export 'src/auth/sign_in_method.dart';
export 'src/di/core_dependencies.dart';
export 'src/di/dependency_scope.dart';
export 'src/di/feature_module.dart';
export 'src/domain/money.dart';
export 'src/domain/use_case.dart';
export 'src/error/failure.dart';
export 'src/error/safe_call.dart';
export 'src/network/api_config.dart';
export 'src/network/auth/auth_tokens.dart';
export 'src/network/auth/token_refresher.dart';
export 'src/network/auth/token_storage.dart';
export 'src/network/dio_factory.dart';
export 'src/network/interceptors/auth_interceptor.dart';
export 'src/network/interceptors/retry_interceptor.dart';
