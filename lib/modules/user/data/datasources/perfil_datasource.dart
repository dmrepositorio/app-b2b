// Project imports:
import 'package:app_jspecas/core/data/datasources/rest_client.dart';

/// E-mail e senha do vendedor. Os dois moram no ERP (TSIUSU): a senha é a
/// mesma do Sankhya, e a API grava lá. A política de senha (mínimo, números,
/// sequência, repetição) é do Sankhya; a recusa volta com o texto dele.
class PerfilDatasource {
  final RestClient restClient;

  PerfilDatasource({required this.restClient});

  Future<void> alterarSenha({
    required String atual,
    required String nova,
  }) async {
    await restClient.patch(
      '/gateway/perfil/senha',
      body: {'senha_atual': atual, 'nova_senha': nova},
    );
  }

  /// Devolve o e-mail como ficou gravado (a API normaliza em minúsculas).
  Future<String> alterarEmail({required String email}) async {
    final resposta = await restClient.patch(
      '/gateway/perfil/email',
      body: {'email': email},
    );

    if (resposta is Map && resposta['email'] is String) {
      return resposta['email'] as String;
    }
    return email.trim().toLowerCase();
  }
}
