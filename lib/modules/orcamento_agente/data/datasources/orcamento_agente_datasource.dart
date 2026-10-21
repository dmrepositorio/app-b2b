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

  /// Outra marca, ou o código existe inativo no cadastro.
  final String? nota;

  const ItemOrcamento({
    required this.linha,
    this.codigo,
    this.descricao,
    required this.quantidade,
    required this.situacao,
    this.produto,
    this.opcoes = const [],
    this.nota,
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
      nota: json['nota']?.toString(),
    );
  }
}

/// Andamento do orçamento: o servidor busca em segundo plano.
class TrabalhoOrcamento {
  final String id;

  /// Nome do arquivo (ou "Pedido colado em …").
  final String? nome;

  /// Cliente cujo preço foi usado; nulo é a tabela base.
  final int? codparc;

  /// lendo · buscando · pronto · erro
  final String status;
  final String? erro;
  final int total;
  final int feitos;
  final List<ItemOrcamento> itens;

  const TrabalhoOrcamento({
    required this.id,
    this.nome,
    this.codparc,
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
        nome: json['nome']?.toString(),
        codparc: int.tryParse('${json['codparc']}'),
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

/// Um orçamento na lista da tela inicial.
class ResumoOrcamento {
  final String id;
  final String nome;
  final int? codparc;

  /// lendo · buscando · pronto · erro
  final String status;
  final DateTime? criadoEm;
  final int itens;
  final int encontrados;

  const ResumoOrcamento({
    required this.id,
    required this.nome,
    this.codparc,
    required this.status,
    this.criadoEm,
    this.itens = 0,
    this.encontrados = 0,
  });

  bool get pronto => status == 'pronto';
  bool get rodando => status == 'lendo' || status == 'buscando';

  factory ResumoOrcamento.fromJson(Map<String, dynamic> json) =>
      ResumoOrcamento(
        id: json['id'].toString(),
        nome: json['nome']?.toString() ?? 'Orçamento',
        codparc: int.tryParse('${json['codparc']}'),
        status: json['status']?.toString() ?? 'pronto',
        criadoEm: DateTime.tryParse('${json['criado_em']}')?.toLocal(),
        itens: int.tryParse('${json['itens']}') ?? 0,
        encontrados: int.tryParse('${json['encontrados']}') ?? 0,
      );
}

/// Agente de orçamento: manda o pedido do cliente (texto ou planilha) e
/// acompanha a busca de cada item. Os prontos ficam salvos no servidor.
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

  /// Os orçamentos do vendedor, do mais novo ao mais velho.
  Future<List<ResumoOrcamento>> listar() async {
    final response = await restClient.get('/orcamento-agente');
    final map = response is Map ? response : const {};
    final lista = response is List ? response : (map['data'] as List? ?? []);
    return lista
        .whereType<Map>()
        .map((e) => ResumoOrcamento.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Map<String, dynamic> _dados(dynamic response) {
    final map = Map<String, dynamic>.from(response as Map);
    return map['data'] is Map ? Map<String, dynamic>.from(map['data']) : map;
  }
}
