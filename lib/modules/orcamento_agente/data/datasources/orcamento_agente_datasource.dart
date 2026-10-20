// Package imports:
import 'package:dio/dio.dart';

// Project imports:
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/modules/stock/data/datasources/stock_datasource.dart';

enum SituacaoItem { encontrado, duvida, naoEncontrado }

/// Um item do pedido do cliente, com o produto que a busca achou.
class ItemOrcamento {
  /// Linha do pedido original, para o vendedor achar no texto do cliente.
  final int linha;
  final String? codigo;
  final String? descricao;
  final int quantidade;
  final SituacaoItem situacao;
  final StockProduct? produto;

  /// Candidatos quando é dúvida: o agente não escolhe por ele.
  final List<StockProduct> opcoes;

  const ItemOrcamento({
    required this.linha,
    this.codigo,
    this.descricao,
    required this.quantidade,
    required this.situacao,
    this.produto,
    this.opcoes = const [],
  });

  factory ItemOrcamento.fromJson(Map<String, dynamic> json) {
    StockProduct? produto(dynamic p) => p is Map
        ? StockProduct.fromJson(Map<String, dynamic>.from(p))
        : null;

    return ItemOrcamento(
      linha: int.tryParse(json['linha'].toString()) ?? 0,
      codigo: json['codigo']?.toString(),
      descricao: json['descricao']?.toString(),
      quantidade: int.tryParse(json['quantidade'].toString()) ?? 1,
      situacao: switch (json['situacao']) {
        'encontrado' => SituacaoItem.encontrado,
        'duvida' => SituacaoItem.duvida,
        _ => SituacaoItem.naoEncontrado,
      },
      produto: produto(json['produto']),
      opcoes: ((json['opcoes'] as List?) ?? [])
          .map(produto)
          .whereType<StockProduct>()
          .toList(),
    );
  }
}

/// Andamento do orçamento: o servidor busca em segundo plano.
class TrabalhoOrcamento {
  final String id;

  /// lendo · buscando · pronto · erro
  final String status;
  final String? erro;
  final int total;
  final int feitos;
  final List<ItemOrcamento> itens;

  const TrabalhoOrcamento({
    required this.id,
    required this.status,
    this.erro,
    this.total = 0,
    this.feitos = 0,
    this.itens = const [],
  });

  bool get rodando => status == 'lendo' || status == 'buscando';

  factory TrabalhoOrcamento.fromJson(Map<String, dynamic> json) =>
      TrabalhoOrcamento(
        id: json['id'].toString(),
        status: json['status']?.toString() ?? 'erro',
        erro: json['erro']?.toString(),
        total: int.tryParse(json['total'].toString()) ?? 0,
        feitos: int.tryParse(json['feitos'].toString()) ?? 0,
        itens: ((json['itens'] as List?) ?? [])
            .whereType<Map>()
            .map((e) => ItemOrcamento.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );
}

/// Agente de orçamento: manda o pedido do cliente (texto ou planilha) e
/// acompanha a busca de cada item. Só consulta — não mexe no carrinho.
class OrcamentoAgenteDatasource {
  final RestClient restClient;

  const OrcamentoAgenteDatasource({required this.restClient});

  /// Começa o orçamento. Com `planilha`, o texto é ignorado.
  Future<String> criar({
    String? texto,
    ({String nome, List<int> bytes})? planilha,
    required int codemp,
    int? codparc,
  }) async {
    final body = planilha != null
        ? FormData.fromMap({
            'arquivo': MultipartFile.fromBytes(
              planilha.bytes,
              filename: planilha.nome,
            ),
            'codemp': codemp,
            if (codparc != null) 'codparc': codparc,
          })
        : {
            'texto': texto ?? '',
            'codemp': codemp,
            if (codparc != null) 'codparc': codparc,
          };

    final response = await restClient.post('/orcamento-agente', body: body);
    return _dados(response)['id'].toString();
  }

  Future<TrabalhoOrcamento> consultar(String id) async {
    final response = await restClient.get('/orcamento-agente/$id');
    return TrabalhoOrcamento.fromJson(_dados(response));
  }

  Map<String, dynamic> _dados(dynamic response) {
    final map = Map<String, dynamic>.from(response as Map);
    return map['data'] is Map ? Map<String, dynamic>.from(map['data']) : map;
  }
}
