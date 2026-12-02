// Package imports:
import 'package:sentry_flutter/sentry_flutter.dart';

// Project imports:
import 'package:app_jspecas/core/errors/exceptions.dart';

/// Filtra eventos antes do envio ao Sentry.
///
/// Falhas esperadas de rede (`ServerException` com `statusCode == 0`, como
/// queda de conexão ou timeout) são descartadas para não gerar issues de nível
/// `error` nem ruído no painel. Erros reais do servidor (4xx/5xx) seguem
/// normalmente com o texto do novo `ServerException.toString()`.
SentryEvent? filterSentryEvent(SentryEvent event, Hint hint) {
  if (_isNetworkServerException(event.throwable)) {
    return null;
  }

  final exceptions = event.exceptions;
  if (exceptions != null &&
      exceptions.any((e) => _isNetworkServerException(e.throwable))) {
    return null;
  }

  return event;
}

bool _isNetworkServerException(Object? error) {
  return error is ServerException && error.isNetworkError;
}
