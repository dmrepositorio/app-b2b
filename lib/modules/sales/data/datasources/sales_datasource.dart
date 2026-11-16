// Project imports:
import 'package:app_jspecas/core/data/datasources/rest_client.dart';

/// Veículo devolvido pela consulta de placa.
///
/// `marca`/`modelo` vêm normalizados pela API para o formato que o catálogo
/// entende; `marcaOrigem`/`modeloOrigem` são o texto cru da APIBrasil, exibido
/// para o vendedor conferir se a placa trouxe o carro certo.
class Vehicle {
  final String placa;
  final String? marca;
  final String? modelo;
  final String? ano;
  final String? chassi;
  final String? marcaOrigem;
  final String? modeloOrigem;

  /// Veio do cache da API — não consumiu saldo.
  final bool cache;

  const Vehicle({
    required this.placa,
    this.marca,
    this.modelo,
    this.ano,
    this.chassi,
    this.marcaOrigem,
    this.modeloOrigem,
    this.cache = false,
  });

  bool get identificado => marca != null && modelo != null;

  String get descricao {
    final partes = [marca, modelo, ano].where((p) => p != null).toList();
    return partes.isEmpty ? placa : partes.join(' ');
  }

  factory Vehicle.fromJson(Map<String, dynamic> json) => Vehicle(
        placa: json['placa'].toString(),
        marca: json['marca'],
        modelo: json['modelo'],
        ano: json['ano']?.toString(),
        chassi: json['chassi'],
        marcaOrigem: json['marca_origem'],
        modeloOrigem: json['modelo_origem'],
        cache: json['cache'] == true,
      );
}

/// Peça do catálogo com os produtos da Social que casaram com ela.
///
/// O casamento é por sufixo do código de fabricante e erra às vezes (medido:
/// ~6 suspeitos em 60). Por isso são *candidatos* — quem confirma é o vendedor.
class CatalogPart {
  final String nome;
  final String? categoria;
  final double? precoReferencia;
  final List<StockMatch> produtos;

  const CatalogPart({
    required this.nome,
    this.categoria,
    this.precoReferencia,
    required this.produtos,
  });

  bool get temEstoque => produtos.any((p) => p.disponivel > 0);

  factory CatalogPart.fromJson(Map<String, dynamic> json) {
    final catalogo = (json['catalogo'] ?? {}) as Map<String, dynamic>;

    return CatalogPart(
      nome: (catalogo['nome'] ?? '').toString(),
      categoria: catalogo['categoria'],
      precoReferencia:
          double.tryParse(catalogo['preco_referencia']?.toString() ?? ''),
      produtos: ((json['produtos'] ?? []) as List)
          .map((e) => StockMatch.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

/// Produto da Social que casou com uma peça do catálogo.
class StockMatch {
  final int codprod;
  final String descricao;
  final String? referencia;
  final num disponivel;

  const StockMatch({
    required this.codprod,
    required this.descricao,
    this.referencia,
    required this.disponivel,
  });

  factory StockMatch.fromJson(Map<String, dynamic> json) => StockMatch(
        codprod: int.parse(json['codprod'].toString()),
        descricao: (json['descrprod'] ?? '').toString(),
        referencia: json['referencia'],
        disponivel: num.tryParse(json['disponivel'].toString()) ?? 0,
      );
}

/// Forma de pagamento (TGFTPV).
class Negotiation {
  final int codtipvenda;
  final String descricao;

  /// Já usada por este vendedor — vem primeiro na lista.
  final bool doVendedor;

  /// Negociação Pix: o ERP só confirma o pedido depois de gerada a cobrança.
  final bool pix;

  /// % que o ERP soma ao preço de tabela nesta negociação (343 = 3). O preço
  /// do catálogo vem sem ele.
  final double juroNoPreco;

  /// % de desconto por item que o ERP aceita sem liberação. Nulo = não
  /// sabido (catálogo baixado antes do campo existir): sem aviso.
  final double? descontoMaximo;

  /// Teto do total do pedido quando o vendedor aumenta o preço. Nulo = sem.
  final double? valorMaximo;

  const Negotiation({
    required this.codtipvenda,
    required this.descricao,
    required this.doVendedor,
    this.pix = false,
    this.juroNoPreco = 0,
    this.descontoMaximo,
    this.valorMaximo,
  });

  factory Negotiation.fromJson(Map<String, dynamic> json) => Negotiation(
        codtipvenda: int.parse(json['codtipvenda'].toString()),
        descricao: json['descricao'].toString(),
        doVendedor: json['do_vendedor'] == true,
        pix: json['pix'] == true,
        juroNoPreco: double.tryParse('${json['juro_no_preco'] ?? 0}') ?? 0,
        descontoMaximo: double.tryParse('${json['desconto_maximo']}'),
        valorMaximo: double.tryParse('${json['valor_maximo']}'),
      );
}

/// Uma forma de entrega para o cliente: retirar na Social, Social-Redespacho
/// ou transportadora com rota até a cidade dele — a mesma lista do ERP.
/// Pedido principal validado: a entrega que o complemento herda.
class PedidoPrincipal {
  final int nunota;
  final int? codcontatoEntrega;
  final String? enderecoEntrega;
  final String? cidadeEntrega;
  final int? codparctransp;
  final String? nometransp;

  const PedidoPrincipal({
    required this.nunota,
    this.codcontatoEntrega,
    this.enderecoEntrega,
    this.cidadeEntrega,
    this.codparctransp,
    this.nometransp,
  });

  factory PedidoPrincipal.fromJson(Map<String, dynamic> j) => PedidoPrincipal(
        nunota: int.parse('${j['nunota']}'),
        codcontatoEntrega: j['codcontato_entrega'] == null
            ? null
            : int.tryParse('${j['codcontato_entrega']}'),
        enderecoEntrega: j['endereco_entrega'] as String?,
        cidadeEntrega: j['cidade_entrega'] as String?,
        codparctransp: j['codparctransp'] == null
            ? null
            : int.tryParse('${j['codparctransp']}'),
        nometransp: j['nometransp'] as String?,
      );
}

/// Endereço onde o pedido é entregue. `codcontato` nulo = o do cadastro.
class EnderecoEntrega {
  final int? codcontato;
  final String? descricao;
  final String? cep;
  final String? logradouro;
  final String? numero;
  final String? complemento;
  final String? bairro;
  final int? codcid;
  final String? cidade;
  final String? uf;

  const EnderecoEntrega({
    this.codcontato,
    this.descricao,
    this.cep,
    this.logradouro,
    this.numero,
    this.complemento,
    this.bairro,
    this.codcid,
    this.cidade,
    this.uf,
  });

  factory EnderecoEntrega.fromJson(Map<String, dynamic> j) => EnderecoEntrega(
        codcontato: j['codcontato'] == null ? null : int.tryParse('${j['codcontato']}'),
        descricao: j['descricao'] as String?,
        cep: j['cep'] as String?,
        logradouro: j['logradouro'] as String?,
        numero: j['numero']?.toString(),
        complemento: j['complemento'] as String?,
        bairro: j['bairro'] as String?,
        codcid: j['codcid'] == null ? null : int.tryParse('${j['codcid']}'),
        cidade: j['cidade'] as String?,
        uf: j['uf'] as String?,
      );

  /// "Rua 5, 2000 · Setor Oeste".
  String get linha => [
        [logradouro, numero].where((p) => p != null && p.isNotEmpty).join(', '),
        bairro,
      ].where((p) => p != null && p.isNotEmpty).join(' · ');
}

class CidadeEntrega {
  final int codcid;
  final String nome;

  const CidadeEntrega({required this.codcid, required this.nome});
}

/// O que o vendedor vê ao escolher o cliente: situação na Social, crédito de
/// devolução e cidade–UF. `bloqueado` é só aviso — o pedido segue para o ERP.
class SituacaoCliente {
  final String? situacao;
  final bool bloqueado;
  final double credito;
  final String? cidadeUf;

  const SituacaoCliente({
    this.situacao,
    required this.bloqueado,
    required this.credito,
    this.cidadeUf,
  });

  factory SituacaoCliente.fromJson(Map<String, dynamic> json) => SituacaoCliente(
        situacao: json['situacao'] as String?,
        bloqueado: json['bloqueado'] == true,
        credito: double.tryParse('${json['credito'] ?? 0}') ?? 0,
        cidadeUf: json['cidade_uf'] as String?,
      );
}

class OpcaoEntrega {
  final int codparc;
  final String nome;

  /// Tabela de frete da transportadora ("USE TRANSPORTE (G5)").
  final String? descricao;

  /// `RS` retirar na Social, `FS` Social-Redespacho, `TE` terceirizada.
  final String tipo;

  /// Frete calculado pelo ERP para o total enviado na consulta.
  final double vlrfrete;

  /// `C` a Social paga, `F` o cliente paga, `S`/`R` sem frete (retirada).
  final String? cifFob;

  /// Pedido a partir do qual vira CIF. 0 = sem mínimo.
  final double minimoCif;

  /// É a do cadastro do cliente.
  final bool padrao;

  const OpcaoEntrega({
    required this.codparc,
    required this.nome,
    this.descricao,
    required this.tipo,
    required this.vlrfrete,
    this.cifFob,
    this.minimoCif = 0,
    this.padrao = false,
  });

  factory OpcaoEntrega.fromJson(Map<String, dynamic> json) => OpcaoEntrega(
        codparc: int.parse(json['codparc'].toString()),
        nome: (json['nome'] ?? '').toString(),
        descricao: json['descricao']?.toString(),
        tipo: (json['tipo'] ?? '').toString(),
        vlrfrete: num.tryParse(json['vlrfrete'].toString())?.toDouble() ?? 0,
        cifFob: json['cif_fob']?.toString(),
        minimoCif: num.tryParse(json['minimo_cif'].toString())?.toDouble() ?? 0,
        padrao: json['padrao'] == true,
      );
}

/// Cobrança Pix de um pedido.
class PixCharge {
  final int nunota;
  final double valor;
  final String? copiaECola;
  final DateTime? expiraEm;
  final DateTime? pagoEm;

  /// `pago`, `aguardando` ou `expirado` — já calculada pela API.
  final String situacao;

  const PixCharge({
    required this.nunota,
    required this.valor,
    this.copiaECola,
    this.expiraEm,
    this.pagoEm,
    required this.situacao,
  });

  bool get aguardando => situacao == 'aguardando';

  factory PixCharge.fromJson(Map<String, dynamic> json) => PixCharge(
        nunota: int.parse(json['nunota'].toString()),
        valor: double.tryParse(json['valor']?.toString() ?? '') ?? 0,
        copiaECola: json['copia_e_cola']?.toString(),
        expiraEm: DateTime.tryParse(json['expira_em']?.toString() ?? '')
            ?.toLocal(),
        pagoEm: DateTime.tryParse(json['pago_em']?.toString() ?? '')?.toLocal(),
        situacao: (json['situacao'] ?? '').toString(),
      );
}

/// Item que o vendedor montou na tela, antes de virar pedido.
class SaleItem {
  final int codprod;
  final String descricao;
  final String? referencia;
  int quantidade;
  double valorUnitario;

  /// Unidade da quantidade (CX, PT...); nula = padrão do produto.
  final String? codvol;

  /// Preço unitário combinado pelo vendedor, na unidade do item. Nulo = o
  /// preço do ERP.
  final double? precoAjustado;

  SaleItem({
    required this.codprod,
    required this.descricao,
    this.referencia,
    this.quantidade = 1,
    this.valorUnitario = 0,
    this.codvol,
    this.precoAjustado,
  });

  double get total => quantidade * valorUnitario;
}

/// Pedido já gravado no ERP.
class SalesOrder {
  final int nunota;
  final int? numnota;
  final int codparc;
  final String? nomeparc;
  final double valor;
  final String statusDescricao;
  final DateTime? dtneg;

  /// O ERP gravou o pedido mas ele depende de liberação (crédito, inadimplência).
  final bool bloqueado;

  /// Gravado no ERP mas ainda não confirmado (AD_OFFLINE = 'S'): dá para
  /// editar e ainda não conta como venda.
  final bool rascunho;
  final List<String> avisos;
  final List<SalesOrderItem> itens;

  const SalesOrder({
    required this.nunota,
    this.numnota,
    required this.codparc,
    this.nomeparc,
    required this.valor,
    required this.statusDescricao,
    this.dtneg,
    this.bloqueado = false,
    this.rascunho = false,
    this.avisos = const [],
    this.itens = const [],
  });

  factory SalesOrder.fromJson(Map<String, dynamic> json) => SalesOrder(
        nunota: int.parse(json['nunota'].toString()),
        numnota: json['numnota'] == null
            ? null
            : int.tryParse(json['numnota'].toString()),
        codparc: int.parse(json['codparc'].toString()),
        nomeparc: json['nomeparc'],
        valor: double.tryParse(json['valor'].toString()) ?? 0,
        statusDescricao:
            (json['status_desc'] ?? json['status'] ?? '').toString(),
        dtneg: DateTime.tryParse(json['dtneg']?.toString() ?? ''),
        bloqueado: json['bloqueado'] == true,
        rascunho: json['rascunho'] == true,
        avisos:
            ((json['avisos'] ?? []) as List).map((a) => a.toString()).toList(),
        itens: ((json['itens'] ?? []) as List)
            .map((e) => SalesOrderItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class SalesOrderItem {
  /// Posição do item dentro da nota. É por ela que a API altera e remove —
  /// o mesmo produto pode aparecer em mais de uma linha.
  final int sequencia;
  final int codprod;
  final String descricao;
  final num quantidade;
  final double valorTotal;

  /// Unidade em que o item foi vendido; a quantidade já vem nela.
  final String? unidade;

  /// Preço unitário líquido (com o ajuste do vendedor ou a promoção).
  final double? valorUnitario;

  /// Preço do ERP por unidade do item, antes do ajuste.
  final double? precoBase;

  final double descontoPercentual;

  const SalesOrderItem({
    this.sequencia = 0,
    required this.codprod,
    required this.descricao,
    required this.quantidade,
    required this.valorTotal,
    this.unidade,
    this.valorUnitario,
    this.precoBase,
    this.descontoPercentual = 0,
  });

  /// O preço saiu diferente do ERP: a tela risca o base.
  bool get precoAlterado =>
      valorUnitario != null &&
      precoBase != null &&
      (valorUnitario! - precoBase!).abs() >= 0.005;

  factory SalesOrderItem.fromJson(Map<String, dynamic> json) => SalesOrderItem(
        sequencia: int.tryParse(json['sequencia']?.toString() ?? '') ?? 0,
        codprod: int.parse(json['codprod'].toString()),
        descricao: (json['descrprod'] ?? '').toString(),
        quantidade: num.tryParse(json['quantidade'].toString()) ?? 0,
        valorTotal: double.tryParse(json['valor_total'].toString()) ?? 0,
        unidade: json['unidade']?.toString(),
        valorUnitario: double.tryParse('${json['valor_unitario']}'),
        precoBase: double.tryParse('${json['preco_base']}'),
        descontoPercentual:
            double.tryParse('${json['desconto_percentual'] ?? 0}') ?? 0,
      );
}

class SalesDatasource {
  final RestClient restClient;

  const SalesDatasource({required this.restClient});

  Future<List<SalesOrder>> orders(int sellerId, {int limit = 50}) async {
    final response = await restClient.get(
      '/orders',
      queryParameters: {'seller_id': sellerId, 'limit': limit},
    );

    return (response as List)
        .map((e) => SalesOrder.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Pedidos da própria empresa, no B2B.
  Future<List<SalesOrder>> ordersByCustomer(int customerId,
      {int limit = 50}) async {
    final response = await restClient.get(
      '/orders',
      queryParameters: {'customer_id': customerId, 'limit': limit},
    );

    return (response as List)
        .map((e) => SalesOrder.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<SalesOrder> order(int nunota) async {
    final response = await restClient.get('/orders/$nunota');
    return SalesOrder.fromJson(response as Map<String, dynamic>);
  }

  Future<Vehicle> plate(String placa) async {
    final response = await restClient.get('/plate/$placa');
    return Vehicle.fromJson(response as Map<String, dynamic>);
  }

  Future<List<CatalogPart>> parts({
    required String marca,
    required String modelo,
    String? ano,
    required int codemp,
    int limit = 20,
  }) async {
    final response = await restClient.get(
      '/catalog/parts',
      queryParameters: {
        'marca': marca,
        'modelo': modelo,
        if (ano != null) 'ano': ano,
        'codemp': codemp,
        'limit': limit,
      },
    );

    return (response as List)
        .map((e) => CatalogPart.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Negotiation>> negotiations(int sellerId) async {
    final response = await restClient.get(
      '/negotiations',
      queryParameters: {'seller_id': sellerId},
    );

    return (response as List)
        .map((e) => Negotiation.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// `uuid` + `revisao` fazem o envio ser idempotente: reenvio com a mesma
  /// revisão devolve o pedido que já existe em vez de criar outro, e revisão
  /// maior refaz o pedido no ERP com o que o vendedor editou.
  Future<SalesOrder> create({
    required int codparc,
    required int codvend,
    required int codemp,
    required int codtipvenda,
    double? vlrfrete,
    int? codparctransp,
    int? codcontatoEntrega,
    int? nunotaPrincipal,
    bool aguardaComplemento = false,
    String? observacao,
    required List<SaleItem> itens,
    String? uuid,
    int? revisao,
  }) async {
    final response = await restClient.post(
      '/orders',
      body: {
        'codparc': codparc,
        'codvend': codvend,
        'codemp': codemp,
        'codtipvenda': codtipvenda,
        if (uuid != null) 'uuid': uuid,
        if (revisao != null) 'revisao': revisao,
        if (vlrfrete != null && vlrfrete > 0) 'vlrfrete': vlrfrete,
        // Sem ela o ERP usa a transportadora do cadastro do cliente.
        if (codparctransp != null) 'codparctransp': codparctransp,
        // Endereço salvo do cliente; sem ele, entrega no do cadastro.
        if (codcontatoEntrega != null) 'codcontato_entrega': codcontatoEntrega,
        // Complemento: a API herda do principal a entrega e usa a TOP dele.
        if (nunotaPrincipal != null) 'nunota_principal': nunotaPrincipal,
        if (aguardaComplemento) 'aguarda_complemento': true,
        // Vai para o TGFCAB.AD_OBSPED, como na web.
        if (observacao != null && observacao.trim().isNotEmpty)
          'observacao': observacao.trim(),
        'itens': itens
            .map((i) => {
                  'codprod': i.codprod,
                  'quantidade': i.quantidade,
                  'valor_unitario': i.valorUnitario,
                  if (i.codvol != null) 'codvol': i.codvol,
                  if (i.precoAjustado != null) 'preco_ajustado': i.precoAjustado,
                })
            .toList(),
      },
    );

    return SalesOrder.fromJson(response as Map<String, dynamic>);
  }

  /// Formas de entrega do cliente com o frete que o ERP calcula para este
  /// total. Online: depende de rota, cidade e tabela que só o ERP tem.
  ///
  /// `codcid`: cidade de entrega escolhida; sem ela, a do cadastro do cliente.
  Future<List<OpcaoEntrega>> opcoesEntrega(
    int codparc,
    double total, {
    int? codcid,
  }) async {
    final response = await restClient.get(
      '/carriers/opcoes',
      queryParameters: {
        'codparc': codparc,
        'total': total,
        if (codcid != null) 'codcid': codcid,
      },
    );

    return (response as List)
        .map((e) => OpcaoEntrega.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Confere o pedido principal de um complemento: existe, é deste cliente,
  /// aguarda complemento e não foi faturado. Recusa vem como ServerException
  /// com a mensagem para a tela.
  Future<PedidoPrincipal> pedidoPrincipal(int nunota, int codparc) async {
    final response = await restClient.get(
      '/orders/$nunota/principal',
      queryParameters: {'codparc': codparc},
    );
    return PedidoPrincipal.fromJson(response as Map<String, dynamic>);
  }

  /// Endereços de entrega do cliente: o do cadastro (primeiro, sem
  /// `codcontato`) e os salvos no ERP.
  Future<List<EnderecoEntrega>> enderecosEntrega(int codparc) async {
    final response = await restClient.get('/customers/$codparc/enderecos');
    return (response as List)
        .map((e) => EnderecoEntrega.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Cidades da UF do cliente: entrega só na mesma UF (fiscal).
  Future<({String uf, List<CidadeEntrega> cidades})> cidadesEntrega(
      int codparc) async {
    final response =
        await restClient.get('/customers/$codparc/cidades') as Map<String, dynamic>;
    return (
      uf: response['uf'] as String,
      cidades: (response['cidades'] as List)
          .map((c) => CidadeEntrega(
                codcid: int.parse('${c['codcid']}'),
                nome: '${c['nome']}',
              ))
          .toList(),
    );
  }

  /// Cadastra o endereço no ERP (vira contato do cliente) e devolve ele.
  /// Rua, bairro e cidade saem do CEP; `codcid` trava na cidade escolhida.
  Future<EnderecoEntrega> criarEnderecoEntrega(
    int codparc, {
    required String cep,
    required String numero,
    String? complemento,
    String? descricao,
    int? codcid,
  }) async {
    final response = await restClient.post(
      '/customers/$codparc/enderecos',
      body: {
        'cep': cep,
        'numero': numero,
        if (complemento != null && complemento.isNotEmpty) 'complemento': complemento,
        if (descricao != null && descricao.isNotEmpty) 'descricao': descricao,
        if (codcid != null) 'codcid': codcid,
      },
    );
    return EnderecoEntrega.fromJson(response as Map<String, dynamic>);
  }

  /// Situação, crédito e cidade do cliente. Online: vem do ERP.
  Future<SituacaoCliente> situacaoCliente(int codparc) async {
    final response = await restClient.get('/customers/$codparc/situacao');
    return SituacaoCliente.fromJson(response as Map<String, dynamic>);
  }

  /// Gera a cobrança (ou devolve a vigente). Tem que vir antes do
  /// `confirmar`: o ERP recusa confirmar pedido Pix sem cobrança.
  Future<PixCharge> gerarPix(int nunota) async {
    final response = await restClient.post('/orders/$nunota/pix');
    return PixCharge.fromJson(response as Map<String, dynamic>);
  }

  Future<PixCharge> pix(int nunota) async {
    final response = await restClient.get('/orders/$nunota/pix');
    return PixCharge.fromJson(response as Map<String, dynamic>);
  }

  /// Envia de verdade: confirma a nota no ERP e tira a marca de rascunho.
  /// `pix` vem preenchido quando a negociação do pedido é Pix.
  Future<({SalesOrder pedido, PixCharge? pix})> confirmar(int nunota) async {
    final response =
        await restClient.post('/orders/$nunota/confirmar') as Map<String, dynamic>;
    final pix = response['pix'];
    return (
      pedido: SalesOrder.fromJson(response),
      pix: pix is Map<String, dynamic> ? PixCharge.fromJson(pix) : null,
    );
  }
}
