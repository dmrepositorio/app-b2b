// Package imports:
import 'package:dio/dio.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/config/environment_config.dart';

class DioOptions {
  final BaseOptions _baseOptions = BaseOptions(
      baseUrl: getIt<EnvironmentConfig>().apiBaseUrl,
      headers: {
        'Content-Type': 'application/json',
        'X-API-KEY': getIt<EnvironmentConfig>().apiKey,
      },
      receiveTimeout: const Duration(seconds: 60),
      connectTimeout: const Duration(seconds: 60),
      responseType: ResponseType.plain,
      validateStatus: (status) {
        return status != null && status < 500;
      });

  BaseOptions get baseOptions => _baseOptions;

  BaseOptions copyWith({
    String? baseUrl,
    Map<String, dynamic>? headers,
    Duration? receiveTimeout,
    Duration? connectTimeout,
    bool Function(int?)? validateStatus,
  }) {
    return BaseOptions(
      baseUrl: baseUrl ?? _baseOptions.baseUrl,
      headers: headers ?? _baseOptions.headers,
      receiveTimeout: receiveTimeout ?? _baseOptions.receiveTimeout,
      connectTimeout: connectTimeout ?? _baseOptions.connectTimeout,
      validateStatus: validateStatus ?? _baseOptions.validateStatus,
    );
  }
}
