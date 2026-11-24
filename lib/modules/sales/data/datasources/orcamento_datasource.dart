// Dart imports:
import 'dart:typed_data';

// Project imports:
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/modules/sales/data/datasources/sales_datasource.dart';

class OrcamentoResumo {
  final int id;
  final int codvend;
  final String? vendedorNome;
  final int codemp;
  final int codparc;
  final String? clienteRazaoSocial;
  final String? clienteNome;
  final String? clienteCnpj;
  final String? prazoVenda;
  final int totalItens;
  final num totalPecas;
  final double valorTotal;
  final DateTime createdAt;

  const OrcamentoResumo({
    required this.id,
    required this.codvend,
    this.vendedorNome,
    required this.codemp,
    required this.codparc,
    this.clienteRazaoSocial,
    this.clienteNome,
    this.clienteCnpj,
    this.prazoVenda,
    required this.totalItens,
    required this.totalPecas,
    required this.valorTotal,
    required this.createdAt,
  });

  String get nomeExibicao =>
      clienteNome ?? clienteRazaoSocial ?? 'Cliente $codparc';

  factory OrcamentoResumo.fromJson(Map<String, dynamic> j) => OrcamentoResumo(
        id: int.parse('${j['id']}'),
        codvend: int.tryParse('${j['codvend']}') ?? 0,
        vendedorNome: j['vendedor_nome']?.toString(),
        codemp: int.tryParse('${j['codemp']}') ?? 1,
        codparc: int.parse('${j['codparc']}'),
        clienteRazaoSocial: j['cliente_razao_social']?.toString(),
        clienteNome: j['cliente_nome']?.toString(),
        clienteCnpj: j['cliente_cnpj']?.toString(),
        prazoVenda: j['prazo_venda']?.toString(),
        totalItens: int.tryParse('${j['total_itens']}') ?? 0,
        totalPecas: num.tryParse('${j['total_pecas']}') ?? 0,
        valorTotal: double.tryParse('${j['valor_total']}') ?? 0,
        createdAt: DateTime.tryParse('${j['created_at']}')?.toLocal() ??
            DateTime.now(),
      );
}

class OrcamentoItem {
  final int seq;
  final int codprod;
  final String? marca;
  final String? codigoCatalogo;
  final String descricaoResumida;
  final String? descricaoComplementar;
  final String unidade;
  final num quantidade;
  final double valorUnitario;
  final double valorDesconto;
  final double valorComDesconto;
  final double valorTotal;

  const OrcamentoItem({
    required this.seq,
    required this.codprod,
    this.marca,
    this.codigoCatalogo,
    required this.descricaoResumida,
    this.descricaoComplementar,
    required this.unidade,
    required this.quantidade,
    required this.valorUnitario,
    required this.valorDesconto,
    required this.valorComDesconto,
    required this.valorTotal,
  });

  factory OrcamentoItem.fromJson(Map<String, dynamic> j) => OrcamentoItem(
        seq: int.tryParse('${j['seq']}') ?? 0,
        codprod: int.parse('${j['codprod']}'),
        marca: j['marca']?.toString(),
        codigoCatalogo: j['codigo_catalogo']?.toString(),
        descricaoResumida: (j['descricao_resumida'] ?? '').toString(),
        descricaoComplementar: j['descricao_complementar']?.toString(),
        unidade: (j['unidade'] ?? 'PC').toString(),
        quantidade: num.tryParse('${j['quantidade']}') ?? 0,
        valorUnitario: double.tryParse('${j['valor_unitario']}') ?? 0,
        valorDesconto: double.tryParse('${j['valor_desconto']}') ?? 0,
        valorComDesconto: double.tryParse('${j['valor_com_desconto']}') ?? 0,
        valorTotal: double.tryParse('${j['valor_total']}') ?? 0,
      );
}

class OrcamentoDetalhe extends OrcamentoResumo {
  final String? vendedorEmail;
  final String? clienteIe;
  final String? clienteEmail;
  final String? clientePerfil;
  final String? clienteEndereco;
  final String? cidadeEntrega;
  final String? transportadora;
  final String? tipoFrete;
  final String? observacao;
  final double valorProdutos;
  final double valorDesconto;
  final double valorComDesconto;
  final double valorFrete;
  final List<OrcamentoItem> itens;

  const OrcamentoDetalhe({
    required super.id,
    required super.codvend,
    super.vendedorNome,
    required super.codemp,
    required super.codparc,
    super.clienteRazaoSocial,
    super.clienteNome,
    super.clienteCnpj,
    super.prazoVenda,
    required super.totalItens,
    required super.totalPecas,
    required super.valorTotal,
    required super.createdAt,
    this.vendedorEmail,
    this.clienteIe,
    this.clienteEmail,
    this.clientePerfil,
    this.clienteEndereco,
    this.cidadeEntrega,
    this.transportadora,
    this.tipoFrete,
    this.observacao,
    required this.valorProdutos,
    required this.valorDesconto,
    required this.valorComDesconto,
    required this.valorFrete,
    required this.itens,
  });

  factory OrcamentoDetalhe.fromJson(Map<String, dynamic> j) => OrcamentoDetalhe(
        id: int.parse('${j['id']}'),
        codvend: int.tryParse('${j['codvend']}') ?? 0,
        vendedorNome: j['vendedor_nome']?.toString(),
        codemp: int.tryParse('${j['codemp']}') ?? 1,
        codparc: int.parse('${j['codparc']}'),
        clienteRazaoSocial: j['cliente_razao_social']?.toString(),
        clienteNome: j['cliente_nome']?.toString(),
        clienteCnpj: j['cliente_cnpj']?.toString(),
        prazoVenda: j['prazo_venda']?.toString(),
        totalItens: int.tryParse('${j['total_itens']}') ?? 0,
        totalPecas: num.tryParse('${j['total_pecas']}') ?? 0,
        valorTotal: double.tryParse('${j['valor_total']}') ?? 0,
        createdAt: DateTime.tryParse('${j['created_at']}')?.toLocal() ??
            DateTime.now(),
        vendedorEmail: j['vendedor_email']?.toString(),
        clienteIe: j['cliente_ie']?.toString(),
        clienteEmail: j['cliente_email']?.toString(),
        clientePerfil: j['cliente_perfil']?.toString(),
        clienteEndereco: j['cliente_endereco']?.toString(),
        cidadeEntrega: j['cidade_entrega']?.toString(),
        transportadora: j['transportadora']?.toString(),
        tipoFrete: j['tipo_frete']?.toString(),
        observacao: j['observacao']?.toString(),
        valorProdutos: double.tryParse('${j['valor_produtos']}') ?? 0,
        valorDesconto: double.tryParse('${j['valor_desconto']}') ?? 0,
        valorComDesconto: double.tryParse('${j['valor_com_desconto']}') ?? 0,
        valorFrete: double.tryParse('${j['valor_frete']}') ?? 0,
        itens: ((j['itens'] ?? []) as List)
            .map((e) => OrcamentoItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class OrcamentoDatasource {
  final RestClient restClient;

  const OrcamentoDatasource({required this.restClient});

  Future<OrcamentoDetalhe> criar({
    required int codparc,
    required int codemp,
    int? codtipvenda,
    int? codparctransp,
    int? codcontatoEntrega,
    String? ciffob,
    double? vlrfrete,
    String? observacao,
    required List<SaleItem> itens,
  }) async {
    final response = await restClient.post(
      '/orcamentos',
      body: {
        'codparc': codparc,
        'codemp': codemp,
        if (codtipvenda != null) 'codtipvenda': codtipvenda,
        if (codparctransp != null) 'codparctransp': codparctransp,
        if (codcontatoEntrega != null) 'codcontato_entrega': codcontatoEntrega,
        if (ciffob != null && ciffob.isNotEmpty) 'ciffob': ciffob,
        if (vlrfrete != null && vlrfrete > 0) 'vlrfrete': vlrfrete,
        if (observacao != null && observacao.trim().isNotEmpty)
          'observacao': observacao.trim(),
        'itens': itens
            .map((i) => {
                  'codprod': i.codprod,
                  'quantidade': i.quantidade,
                  'valor_unitario': i.valorUnitario,
                  if (i.codvol != null) 'codvol': i.codvol,
                  if (i.precoAjustado != null)
                    'preco_ajustado': i.precoAjustado,
                })
            .toList(),
      },
    );
    return OrcamentoDetalhe.fromJson(response as Map<String, dynamic>);
  }

  Future<List<OrcamentoResumo>> listar({
    String? busca,
    int limit = 50,
    int pagina = 1,
  }) async {
    final response = await restClient.get(
      '/orcamentos',
      queryParameters: {
        'limit': limit,
        'pagina': pagina,
        if (busca != null && busca.trim().isNotEmpty) 'busca': busca.trim(),
      },
    );
    return (response as List)
        .map((e) => OrcamentoResumo.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<OrcamentoDetalhe> detalhe(int id) async {
    final response = await restClient.get('/orcamentos/$id');
    return OrcamentoDetalhe.fromJson(response as Map<String, dynamic>);
  }

  Future<Uint8List> baixarPdfBytes(int id) async {
    final response = await restClient.downloadList('/orcamentos/$id/pdf');
    final data = response.data;
    if (response.statusCode != 200 || data == null || data.isEmpty) {
      throw ServerException(
        statusCode: response.statusCode ?? 500,
        title: 'Erro ao gerar PDF',
        message: 'Não foi possível baixar o PDF do orçamento.',
      );
    }
    return Uint8List.fromList(data);
  }

  Future<void> excluir(int id) async {
    await restClient.delete('/orcamentos/$id');
  }
}
