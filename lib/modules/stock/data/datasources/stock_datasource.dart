// Project imports:
import 'package:app_jspecas/core/data/datasources/rest_client.dart';

/// Pasta das fotos de produto; `FOTOS_URL` aponta para outro armazenamento.
const _fotosUrl = String.fromEnvironment(
  'FOTOS_URL',
  defaultValue:
      'https://storage-s3.socialdistribuidora.com.br/social-distribuidora/Img_Produtos',
);

/// Foto pública do produto (`{codprod}_1.png`).
String stockProductImageUrl(int codprod, {int indice = 1}) =>
    '$_fotosUrl/${codprod}_$indice.png';

/// Unidade em que o produto pode ser vendido: a padrão (fator 1) ou uma
/// alternativa da TGFVOA (CX de 10, PT de 50...).
///
/// O ERP grava tudo na padrão e confere o agrupamento mínimo nela; `passo` já
/// vem convertido para esta unidade (AGRUPMIN ÷ fator).
class UnidadeVenda {
  final String codvol;
  final String? descricao;

  /// Unidades padrão em 1 desta.
  final int fator;

  /// Ajuste do preço da embalagem: preço = padrão × fator × multiplicador.
  final double multiplicador;
  final int passo;
  final bool padrao;

  const UnidadeVenda({
    required this.codvol,
    this.descricao,
    this.fator = 1,
    this.multiplicador = 1,
    this.passo = 1,
    this.padrao = false,
  });

  factory UnidadeVenda.fromJson(Map<String, dynamic> json) => UnidadeVenda(
        codvol: json['codvol'].toString(),
        descricao: json['descricao']?.toString(),
        fator: num.tryParse(json['fator'].toString())?.toInt() ?? 1,
        multiplicador:
            double.tryParse(json['multiplicador'].toString()) ?? 1,
        passo: num.tryParse(json['passo'].toString())?.toInt() ?? 1,
        padrao: json['padrao'] == true,
      );

  Map<String, dynamic> toJson() => {
        'codvol': codvol,
        'descricao': descricao,
        'fator': fator,
        'multiplicador': multiplicador,
        'passo': passo,
        'padrao': padrao,
      };

  /// "CX c/ 10" na alternativa; só a sigla na padrão.
  String get rotulo => padrao ? codvol : '$codvol c/ $fator';
}

List<UnidadeVenda> unidadesDoJson(Object? lista) => lista is List
    ? lista
        .map((e) => UnidadeVenda.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList()
    : const [];

/// Produto na busca da aba de estoque.
///
/// Contrato bem menor que o do módulo `product` antigo: imagens, part number,
/// aplicações, categoria e promoção vinham de views `vw_js_app_*` e da tabela
/// `AD_APPPRODUTODETALHE`, que são da JS Peças e não existem na base da Social.
class StockProduct {
  final int codprod;
  final String? descrprod;
  final String? referencia;
  final String? marca;
  final String? unidade;
  final double disponivel;

  /// Falso quando o payload não trouxe `disponivel` (ausente, nulo ou
  /// inválido), permitindo omitir a indicação em vez de exibir "Sem estoque".
  final bool estoqueInformado;

  /// Nulo quando não há preço na tabela vigente. Não usar 0 como "de graça".
  ///
  /// Já é o preço do cliente quando a tabela dele foi informada; senão é o da
  /// tabela base.
  ///
  /// Na promoção vigente já é o preço promocional — é o que o ERP cobra.
  final double? preco;

  /// Preço de tabela quando o produto está em promoção, para a tela riscar.
  /// Nulo fora de promoção.
  final double? precoOriginal;

  /// Preço da tabela base (CODTAB 0), do qual `preco` deriva. Vai junto para o
  /// pedido conseguir recalcular se o cliente mudar, sem voltar ao catálogo.
  final double? precoBase;

  /// Quantidade mínima e o salto entre quantidades. Nulo = vende de 1 em 1.
  /// Quando preenchido, o ERP recusa o pedido inteiro se a quantidade não for
  /// múltipla — a tela precisa travar antes de o vendedor errar.
  final int? agrupamentoMinimo;

  /// Unidades de venda (padrão + alternativas). Vazia em catálogo baixado
  /// antes delas existirem: aí só vale `unidade`.
  final List<UnidadeVenda> unidades;

  const StockProduct({
    required this.codprod,
    this.descrprod,
    this.referencia,
    this.marca,
    this.unidade,
    required this.disponivel,
    this.estoqueInformado = true,
    this.preco,
    this.precoOriginal,
    this.precoBase,
    this.agrupamentoMinimo,
    this.unidades = const [],
  });

  /// O produto visto em outra unidade: preço, saldo e passo convertidos.
  /// `unidade` passa a ser a escolhida. Sem essa unidade, devolve o mesmo.
  ///
  /// Espera o produto na padrão — é assim que ele vem da API e do catálogo.
  StockProduct naUnidade(String? codvol) {
    // Já está nela: converter de novo multiplicaria duas vezes.
    if (codvol == null || codvol == unidade) return this;
    UnidadeVenda? u;
    for (final x in unidades) {
      if (x.codvol == codvol) u = x;
    }
    if (u == null || u.padrao) return this;

    final f = u.fator * u.multiplicador;
    double? conv(double? v) =>
        v == null ? null : (v * f * 100).roundToDouble() / 100;

    return StockProduct(
      codprod: codprod,
      descrprod: descrprod,
      referencia: referencia,
      marca: marca,
      unidade: u.codvol,
      disponivel: (disponivel / u.fator).floorToDouble(),
      estoqueInformado: estoqueInformado,
      preco: conv(preco),
      precoOriginal: conv(precoOriginal),
      precoBase: precoBase == null ? null : precoBase! * f,
      agrupamentoMinimo: u.passo > 1 ? u.passo : null,
      unidades: unidades,
    );
  }

  /// A unidade em que o produto está agora (padrão se não houver lista).
  UnidadeVenda? get unidadeAtual {
    for (final x in unidades) {
      if (x.codvol == unidade) return x;
    }
    return null;
  }

  factory StockProduct.fromJson(Map<String, dynamic> json) {
    final disponivelBruto = json['disponivel'];
    final disponivelLido = disponivelBruto == null
        ? null
        : double.tryParse(disponivelBruto.toString());

    return StockProduct(
      codprod: int.parse(json['codprod'].toString()),
      descrprod: json['descrprod']?.toString(),
      referencia: json['referencia']?.toString(),
      marca: json['marca']?.toString(),
      unidade: json['unidade']?.toString(),
      disponivel: disponivelLido ?? 0,
      estoqueInformado: disponivelLido != null,
      preco: json['preco'] == null
          ? null
          : double.tryParse(json['preco'].toString()),
      precoOriginal: json['preco_original'] == null
          ? null
          : double.tryParse(json['preco_original'].toString()),
      agrupamentoMinimo: json['agrupamento_minimo'] == null
          ? null
          : int.tryParse(json['agrupamento_minimo'].toString()),
      unidades: unidadesDoJson(json['unidades']),
    );
  }

  StockProduct copyWith({
    double? disponivel,
    bool? estoqueInformado,
    double? preco,
    double? precoOriginal,
  }) =>
      StockProduct(
        codprod: codprod,
        descrprod: descrprod,
        referencia: referencia,
        marca: marca,
        unidade: unidade,
        disponivel: disponivel ?? this.disponivel,
        estoqueInformado: estoqueInformado ??
            (disponivel != null ? true : this.estoqueInformado),
        preco: preco ?? this.preco,
        precoOriginal: precoOriginal ?? this.precoOriginal,
        precoBase: precoBase,
        agrupamentoMinimo: agrupamentoMinimo,
        unidades: unidades,
      );
}

/// Saldo numa empresa e local específicos.
class StockLocation {
  final int codemp;
  final String? empresa;
  final int codlocal;
  final String? local;
  final double estoque;
  final double reservado;
  final double disponivel;

  /// Informativo. Em homologação vem igual em todas as linhas (marca da cópia
  /// da base), então não serve para decidir se o saldo está fresco.
  final String? atualizadoEm;

  const StockLocation({
    required this.codemp,
    this.empresa,
    required this.codlocal,
    this.local,
    required this.estoque,
    required this.reservado,
    required this.disponivel,
    this.atualizadoEm,
  });

  factory StockLocation.fromJson(Map<String, dynamic> json) {
    double num_(String k) => double.tryParse(json[k].toString()) ?? 0;

    return StockLocation(
      codemp: int.tryParse(json['codemp'].toString()) ?? 0,
      empresa: json['empresa']?.toString(),
      codlocal: int.tryParse(json['codlocal'].toString()) ?? 0,
      local: json['local']?.toString(),
      estoque: num_('estoque'),
      reservado: num_('reservado'),
      disponivel: num_('disponivel'),
      atualizadoEm: json['atualizado_em']?.toString(),
    );
  }
}

class StockProductDetail extends StockProduct {
  final String? complemento;
  final String? ncm;
  final String? caracteristicas;
  final String? grupo;
  final int? grupoCodigo;
  final List<StockLocation> locais;

  const StockProductDetail({
    required super.codprod,
    super.descrprod,
    super.referencia,
    super.marca,
    super.unidade,
    required super.disponivel,
    super.estoqueInformado = true,
    super.preco,
    super.precoOriginal,
    super.agrupamentoMinimo,
    super.unidades,
    this.complemento,
    this.ncm,
    this.caracteristicas,
    this.grupo,
    this.grupoCodigo,
    required this.locais,
  });

  factory StockProductDetail.fromJson(Map<String, dynamic> json) {
    final base = StockProduct.fromJson(json);
    final grupo = json['grupo'] as Map<String, dynamic>?;

    return StockProductDetail(
      codprod: base.codprod,
      descrprod: base.descrprod,
      referencia: base.referencia,
      marca: base.marca,
      unidade: base.unidade,
      disponivel: base.disponivel,
      estoqueInformado: base.estoqueInformado,
      preco: base.preco,
      precoOriginal: base.precoOriginal,
      agrupamentoMinimo: base.agrupamentoMinimo,
      unidades: base.unidades,
      complemento: json['complemento']?.toString(),
      ncm: json['ncm']?.toString(),
      caracteristicas: json['caracteristicas']?.toString(),
      grupo: grupo?['descricao']?.toString(),
      grupoCodigo: grupo?['codigo'] == null
          ? null
          : int.tryParse(grupo!['codigo'].toString()),
      locais: ((json['estoque_por_local'] as List?) ?? [])
          .map((e) => StockLocation.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

/// Uma página da vitrine. `proximo` nulo significa que acabou — é o que faz a
/// rolagem infinita parar de pedir.
class StockPage {
  final List<StockProduct> produtos;
  final int? proximo;

  const StockPage({required this.produtos, this.proximo});

  factory StockPage.fromJson(Map<String, dynamic> json) {
    return StockPage(
      produtos: ((json['produtos'] as List?) ?? [])
          .map((e) => StockProduct.fromJson(e as Map<String, dynamic>))
          .toList(),
      proximo: json['proximo'] == null
          ? null
          : int.tryParse(json['proximo'].toString()),
    );
  }
}

class StockDatasource {
  final RestClient restClient;

  const StockDatasource({required this.restClient});

  /// `codparc` é opcional e serve só para o preço sair da tabela daquele
  /// cliente. Sem ele o ERP responde com a tabela genérica, que é a de 16 mil
  /// dos clientes ativos — útil como referência, mas não é o preço de venda.
  ///
  /// `termo` vazio devolve a vitrine inteira. `depoisDe` é o cursor da rolagem
  /// infinita: o último `codprod` que a tela já tem.
  ///
  /// `promocao` traz só os produtos em promoção vigente — a aba Ofertas.
  Future<StockPage> search({
    String? termo,
    required int codemp,
    int? codparc,
    int? depoisDe,
    bool promocao = false,
    int limit = 40,
  }) async {
    final response = await restClient.get(
      '/products',
      queryParameters: {
        if (termo != null && termo.isNotEmpty) 'search': termo,
        'codemp': codemp,
        if (codparc != null) 'codparc': codparc,
        if (depoisDe != null) 'depois_de': depoisDe,
        if (promocao) 'promocao': true,
        'limit': limit,
      },
    );

    return StockPage.fromJson(response as Map<String, dynamic>);
  }

  Future<StockProductDetail> byCode({
    required int codprod,
    required int codemp,
    int? codparc,
  }) async {
    final response = await restClient.get(
      '/products/$codprod',
      queryParameters: {
        'codemp': codemp,
        if (codparc != null) 'codparc': codparc,
      },
    );

    return StockProductDetail.fromJson(response as Map<String, dynamic>);
  }

  /// Dos produtos informados, os que estão em promoção para o cliente:
  /// `codprod -> (preco promocional, preco de tabela)`. O catálogo baixado não
  /// sabe de promoção — ela muda todo dia —, então a tela pergunta à API pela
  /// página que já tem. Sem internet devolve vazio e fica o preço do aparelho.
  Future<Map<int, ({double preco, double original})>> promocoes({
    required List<int> codprods,
    required int codemp,
    int? codparc,
  }) async {
    if (codprods.isEmpty) return const {};
    try {
      final response = await restClient.get(
        '/products/promocoes',
        queryParameters: {
          'codprods': codprods.join(','),
          'codemp': codemp,
          if (codparc != null) 'codparc': codparc,
        },
      );
      final map = response as Map<String, dynamic>;
      final inner = map['data'] is Map
          ? map['data'] as Map<String, dynamic>
          : map;
      return {
        for (final e in ((inner['produtos'] as List?) ?? []).whereType<Map>())
          int.parse(e['codprod'].toString()): (
            preco: double.parse(e['preco'].toString()),
            original: double.parse(e['preco_original'].toString()),
          ),
      };
    } catch (_) {
      return const {};
    }
  }

  Future<List<StockProduct>> similares({
    required int codprod,
    required int codemp,
    int? codparc,
  }) async {
    try {
      final response = await restClient.get(
        '/products/$codprod/similares',
        queryParameters: {
          'codemp': codemp,
          if (codparc != null) 'codparc': codparc,
        },
      );
      final map = response as Map<String, dynamic>;
      final inner = map['data'] is Map
          ? map['data'] as Map<String, dynamic>
          : map;
      final lista = (inner['produtos'] as List?) ?? [];
      return lista
          .whereType<Map>()
          .map((e) => StockProduct.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  /// Só os códigos dos similares (TGFPAL), para conferir item semelhante no
  /// carrinho sem puxar preço, estoque ou foto.
  Future<Set<int>> codigosSimilares(int codprod) async {
    try {
      final response = await restClient.get('/products/$codprod/similares/codigos');
      final map = response as Map<String, dynamic>;
      final inner = map['data'] is Map
          ? map['data'] as Map<String, dynamic>
          : map;
      final lista = (inner['codigos'] as List?) ?? const [];
      return {
        for (final c in lista)
          if (int.tryParse(c.toString()) case final n?) n,
      };
    } catch (_) {
      return const {};
    }
  }
}
