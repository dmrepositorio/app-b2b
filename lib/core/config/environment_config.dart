import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/firebase/data/datasources/firebase_datasource.dart';

class EnvironmentConfig {
  final String apiBaseUrl;
  final String appSecret;
  final String appFlavor;
  final String apiKey;
  final bool hasQuickCart;

  EnvironmentConfig({
    required this.apiBaseUrl,
    required this.appSecret,
    required this.appFlavor,
    required this.apiKey,
    this.hasQuickCart = false,
  });

  /// A chave AES do encrypt_shared_preferences precisa ter EXATAMENTE 16
  /// caracteres (`assert(key.length == 16)`). Com outro tamanho, toda gravação
  /// lança AssertionError — que não é Exception e escapa dos catch, congelando
  /// a UI em loading. Normalizamos aqui para nunca depender disso.
  /// Segredo de 16 chars (produção) passa intacto.
  static String _normalizeSecret(String secret) {
    if (secret.length == 16) return secret;
    if (secret.length > 16) return secret.substring(0, 16);
    return secret.padRight(16, '0');
  }

  factory EnvironmentConfig.init() {
    const String apiBaseUrl =
        String.fromEnvironment('API_URL', defaultValue: '');
    const String appSecret =
        String.fromEnvironment('APP_SECRET', defaultValue: '');
    const String appFlavor =
        String.fromEnvironment('APP_FLAVOR', defaultValue: '');
    const String apiKey = String.fromEnvironment('API_KEY', defaultValue: '');
    return EnvironmentConfig(
      apiBaseUrl: apiBaseUrl,
      appSecret: _normalizeSecret(appSecret),
      appFlavor: appFlavor,
      apiKey: apiKey,
      hasQuickCart: getIt<FirebaseDataSource>()
          .firebaseRemoteConfig
          .getBool('B2B_QUICK_CART'),
    );
  }

  ContentConnectKeys get getContentConnectKeys {
    const String accessToken =
        String.fromEnvironment('ACCESS_TOKEN_CONTENTFUL', defaultValue: '');
    const String environment =
        String.fromEnvironment('ENVIRONMENT_CONTENTFUL', defaultValue: '');
    const String spaceId =
        String.fromEnvironment('SPACE_ID_CONTENTFUL', defaultValue: '');
    return ContentConnectKeys(
        accessToken: accessToken, environment: environment, spaceId: spaceId);
  }

  static String? get getSentryConnectDsn {
    return const String.fromEnvironment('SENTRY_DSN');
  }
}

class ContentConnectKeys {
  final String accessToken;
  final String environment;
  final String spaceId;

  ContentConnectKeys({
    required this.accessToken,
    required this.environment,
    required this.spaceId,
  });
}
