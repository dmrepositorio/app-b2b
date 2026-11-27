// Project imports:
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/errors/exceptions.dart';

/// Resultado da tentativa de registrar o check-out.
class CheckoutResultado {
  final bool registrado;
  final String? erro;

  const CheckoutResultado({
    required this.registrado,
    this.erro,
  });
}

/// Check-out de visita: registra a saída do cliente com data/hora e relato
/// livre (até 1.000 caracteres). Salvo apenas localmente no Postgres da API.
class CheckoutService {
  final RestClient restClient;

  const CheckoutService({required this.restClient});

  Future<CheckoutResultado> registrar({
    required int codparc,
    required int codvend,
    String? observacao,
    DateTime? registradoEm,
  }) async {
    final quando = registradoEm ?? DateTime.now();

    try {
      await restClient.post('/checkouts', body: {
        'codparc': codparc,
        'codvend': codvend,
        'registrado_em': quando.toIso8601String(),
        'observacao': (observacao ?? '').trim(),
      });

      return const CheckoutResultado(registrado: true);
    } on ServerException catch (e) {
      return CheckoutResultado(registrado: false, erro: e.message);
    } catch (_) {
      return const CheckoutResultado(
        registrado: false,
        erro: 'Sem conexão. Não foi possível registrar o check-out.',
      );
    }
  }
}
