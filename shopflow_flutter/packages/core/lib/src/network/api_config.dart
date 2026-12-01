import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

/// Configuração da API, injetável e sobrescrevível por ambiente via
/// `--dart-define=API_BASE_URL=https://...`.
final class ApiConfig extends Equatable {
  const ApiConfig({
    required this.baseUrl,
    this.connectTimeout = const Duration(seconds: 10),
    this.receiveTimeout = const Duration(seconds: 15),
    this.enableLogs = false,
  });

  factory ApiConfig.fromEnvironment() => const ApiConfig(
    baseUrl: String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'https://dummyjson.com',
    ),
    enableLogs: kDebugMode,
  );

  final String baseUrl;
  final Duration connectTimeout;
  final Duration receiveTimeout;
  final bool enableLogs;

  @override
  List<Object?> get props => [
    baseUrl,
    connectTimeout,
    receiveTimeout,
    enableLogs,
  ];
}
