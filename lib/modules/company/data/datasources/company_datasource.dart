// Project imports:
import 'package:app_jspecas/core/data/datasources/rest_client.dart';

/// Números do painel da empresa.
class CompanySummary {
  final double compradoMes;
  final int pedidosMes;
  final int pedidosAbertos;
  final double valorAberto;
  final double limiteCredito;

  /// Falso quando o ERP nunca avaliou crédito para esta empresa — que é
  /// diferente de "limite zerado". Só 11% dos cadastros novos têm limite.
  final bool temLimite;
  final DateTime? ultimaCompra;
  final List<CompanyOrder> ultimosPedidos;

  const CompanySummary({
    required this.compradoMes,
    required this.pedidosMes,
    required this.pedidosAbertos,
    required this.valorAberto,
    required this.limiteCredito,
    required this.temLimite,
    this.ultimaCompra,
    this.ultimosPedidos = const [],
  });

  factory CompanySummary.fromJson(Map<String, dynamic> json) => CompanySummary(
        compradoMes: double.tryParse(json['comprado_mes'].toString()) ?? 0,
        pedidosMes: int.tryParse(json['pedidos_mes'].toString()) ?? 0,
        pedidosAbertos: int.tryParse(json['pedidos_abertos'].toString()) ?? 0,
        valorAberto: double.tryParse(json['valor_aberto'].toString()) ?? 0,
        limiteCredito: double.tryParse(json['limite_credito'].toString()) ?? 0,
        temLimite: json['tem_limite'] == true,
        ultimaCompra:
            DateTime.tryParse(json['ultima_compra']?.toString() ?? ''),
        ultimosPedidos: ((json['ultimos_pedidos'] ?? []) as List)
            .map((e) => CompanyOrder.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class CompanyOrder {
  final int nunota;
  final DateTime? dtneg;
  final double valor;
  final String? status;

  const CompanyOrder({
    required this.nunota,
    this.dtneg,
    required this.valor,
    this.status,
  });

  factory CompanyOrder.fromJson(Map<String, dynamic> json) => CompanyOrder(
        nunota: int.parse(json['nunota'].toString()),
        dtneg: DateTime.tryParse(json['dtneg']?.toString() ?? ''),
        valor: double.tryParse(json['valor'].toString()) ?? 0,
        status: json['status'],
      );
}

class CompanyDatasource {
  final RestClient restClient;

  const CompanyDatasource({required this.restClient});

  Future<CompanySummary> summary(int customerId) async {
    final response = await restClient.get(
      '/dashboard/company',
      queryParameters: {'customer_id': customerId},
    );

    return CompanySummary.fromJson(response as Map<String, dynamic>);
  }

  /// Autocadastro.
  ///
  /// `cadastro` só vai quando o CNPJ ainda não é cliente no ERP — a API cria
  /// o parceiro antes da conta. Para quem já é cliente, basta CNPJ e senha.
  Future<String> register({
    required String cnpj,
    required String password,
    Map<String, dynamic>? cadastro,
  }) async {
    final response = await restClient.post(
      '/user',
      body: {
        'cgc_cpf': cnpj,
        'password': password,
        if (cadastro != null) 'cadastro': cadastro,
      },
    );

    return (response as Map)['detalhes']?.toString() ??
        'Cadastro enviado. Verifique o e-mail.';
  }

  /// A API responde 200 quando a conta existe e **404 quando não** — não é um
  /// booleano no corpo. Sem tratar o 404 como resposta válida, cadastrar
  /// sempre pareceria erro de rede.
  Future<bool> hasAccount(String cnpj) async {
    try {
      await restClient.get('/user/exists/$cnpj');
      return true;
    } catch (_) {
      return false;
    }
  }
}
