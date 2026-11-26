// Project imports:
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/modules/stock/data/datasources/catalog_local_datasource.dart';

/// Andamento da carga, para a tela mostrar em vez de uma roda parada. A carga
/// leva ~75s; sem progresso o vendedor acha que travou.
class SyncProgress {
  final String etapa;
  final int feitos;

  /// Nulo enquanto não se sabe o total — a paginação por cursor não conhece o
  /// tamanho de antemão.
  final int? total;

  const SyncProgress(this.etapa, this.feitos, [this.total]);

  double? get fracao =>
      (total == null || total == 0) ? null : (feitos / total!).clamp(0.0, 1.0);
}

/// Puxa o catálogo do servidor para o SQLite.
///
/// Paginado por cursor porque o gateway do Sankhya corta em 5.000 linhas por
/// chamada. Medido contra o ERP: 172.239 produtos em 35 páginas (63s) e
/// 214.924 linhas de estoque em 43 páginas (11s).
class CatalogSync {
  final RestClient restClient;
  final CatalogLocalDatasource local;

  /// Evita duas cargas completas ao mesmo tempo (ex.: Produtos + picker).
  static Future<void>? _cargaEmAndamento;

  /// Totais conhecidos da base, só para a barra de progresso ter denominador.
  /// Se a base crescer, a barra passa de 100% — por isso o `clamp`.
  ///
  /// Produtos conta só os de revenda (`USOPROD = 'R'`), que é o que a carga
  /// traz: 166.962 dos 172.239 ativos.
  static const _totalProdutos = 166962;
  static const _totalEstoque = 214924;

  const CatalogSync({required this.restClient, required this.local});

  /// Primeira carga quando o SQLite está vazio — paginada, com callback por
  /// página de produtos para a UI ir mostrando itens.
  Future<void> cargaInicialSeVazio({
    required int codemp,
    int? codvend,
    void Function(SyncProgress)? aoProgredir,
    void Function()? aoPaginaProdutos,
  }) async {
    if (await local.contarProdutos() > 0) return;

    final emAndamento = _cargaEmAndamento;
    if (emAndamento != null) {
      await emAndamento;
      return;
    }

    final futuro = _cargaInicial(
      codemp: codemp,
      codvend: codvend,
      aoProgredir: aoProgredir,
      aoPaginaProdutos: aoPaginaProdutos,
    );
    _cargaEmAndamento = futuro;
    try {
      await futuro;
    } finally {
      if (identical(_cargaEmAndamento, futuro)) {
        _cargaEmAndamento = null;
      }
    }
  }

  Future<void> _cargaInicial({
    required int codemp,
    int? codvend,
    void Function(SyncProgress)? aoProgredir,
    void Function()? aoPaginaProdutos,
  }) async {
    aoProgredir?.call(const SyncProgress('Preparando', 0));
    await local.limpar();

    await _tabelas(aoProgredir);
    await _carteira(codvend: codvend, aoProgredir: aoProgredir);
    await _produtos(
      aoProgredir: aoProgredir,
      aoPagina: (_) => aoPaginaProdutos?.call(),
    );
    await _estoque(codemp: codemp, aoProgredir: aoProgredir);

    await local.marcarSync('ultima_carga', DateTime.now().toIso8601String());
    aoProgredir?.call(const SyncProgress('Concluído', 1, 1));
  }

  /// Carga completa. Apaga o que havia e refaz.
  ///
  /// Cliente e forma de pagamento vêm antes dos produtos de propósito: são
  /// rápidos, e se algo estiver errado o vendedor descobre em segundos, não
  /// depois de um minuto de download.
  Future<void> completa({
    required int codemp,
    int? codvend,
    void Function(SyncProgress)? aoProgredir,
  }) async {
    aoProgredir?.call(const SyncProgress('Preparando', 0));
    await local.limpar();

    await _tabelas(aoProgredir);
    await _carteira(codvend: codvend, aoProgredir: aoProgredir);
    await _produtos(aoProgredir: aoProgredir);
    await _estoque(codemp: codemp, aoProgredir: aoProgredir);

    await local.marcarSync('ultima_carga', DateTime.now().toIso8601String());
    aoProgredir?.call(const SyncProgress('Concluído', 1, 1));
  }

  /// Complementar: só o que mudou desde a última carga.
  ///
  /// Produto e preço têm carimbo no ERP e vêm filtrados. Estoque não tem
  /// carimbo confiável, e como a varredura inteira custa ~11s sai mais barato
  /// rebuscar tudo do que manter controle de alteração.
  Future<void> complementar({
    required int codemp,
    int? codvend,
    void Function(SyncProgress)? aoProgredir,
  }) async {
    final ultima = await local.lerSync('ultima_carga');

    if (ultima == null) {
      return completa(
        codemp: codemp,
        codvend: codvend,
        aoProgredir: aoProgredir,
      );
    }

    await _tabelas(aoProgredir);
    await _carteira(codvend: codvend, aoProgredir: aoProgredir);
    await _produtos(desde: _paraOracle(ultima), aoProgredir: aoProgredir);
    await _estoque(codemp: codemp, aoProgredir: aoProgredir);

    await local.marcarSync('ultima_carga', DateTime.now().toIso8601String());
    aoProgredir?.call(const SyncProgress('Concluído', 1, 1));
  }

  static bool _estoqueEmAndamento = false;

  /// Rebaixa só o estoque no primeiro uso do dia. O saldo muda o dia todo e
  /// o vendedor raramente toca em "Atualizar". Sem internet fica o que havia.
  Future<void> estoqueDoDia({required int codemp}) async {
    if (_estoqueEmAndamento || _cargaEmAndamento != null) return;
    if (await local.contarProdutos() == 0) return;

    final ultimo = await local.lerSync('ultimo_estoque') ??
        await local.lerSync('ultima_carga');
    final quando = ultimo == null ? null : DateTime.tryParse(ultimo);
    final hoje = DateTime.now();
    if (quando != null &&
        quando.year == hoje.year &&
        quando.month == hoje.month &&
        quando.day == hoje.day) {
      return;
    }

    _estoqueEmAndamento = true;
    try {
      await _estoque(codemp: codemp);
    } catch (_) {
      // Sem rede: tenta de novo na próxima abertura.
    } finally {
      _estoqueEmAndamento = false;
    }
  }

  /// Clientes do vendedor e formas de pagamento — o que o pedido offline
  /// precisa além do produto. Vêm inteiros: são centenas de linhas, não
  /// centenas de milhares, e não compensa paginar.
  Future<void> _carteira({
    int? codvend,
    void Function(SyncProgress)? aoProgredir,
  }) async {
    // Sessão sem vendedor (empresa, por exemplo) não tem carteira nem
    // negociação própria a baixar.
    if (codvend == null) return;

    aoProgredir?.call(const SyncProgress('Clientes', 0));

    // Carteira inteira, não a primeira página: sem o cliente no aparelho o
    // vendedor não consegue nem escolher para quem vender.
    final clientes = await restClient.get(
      '/customers/seller/$codvend',
      queryParameters: {'limit': 5000},
    );
    await local.salvarClientes(
      (clientes as List).cast<Map<String, dynamic>>(),
    );

    aoProgredir?.call(
      SyncProgress('Clientes', (clientes).length, (clientes).length),
    );

    final negociacoes = await restClient.get(
      '/negotiations',
      queryParameters: {'seller_id': codvend},
    );
    await local.salvarNegociacoes(
      (negociacoes as List).cast<Map<String, dynamic>>(),
    );
  }

  Future<void> _tabelas(void Function(SyncProgress)? aoProgredir) async {
    aoProgredir?.call(const SyncProgress('Tabelas de preço', 0));

    final r = await restClient.get('/sync/tabelas-preco');
    final itens = ((r as Map)['itens'] as List? ?? []).cast<Map<String, dynamic>>();

    await local.salvarTabelas(itens);
  }

  Future<void> _produtos({
    String? desde,
    void Function(SyncProgress)? aoProgredir,
    void Function(int feitos)? aoPagina,
  }) async {
    int? cursor;
    var feitos = 0;

    while (true) {
      final r = await restClient.get(
        '/sync/produtos',
        queryParameters: {
          'limit': 5000,
          if (cursor != null) 'depois_de': cursor,
          if (desde != null) 'desde': desde,
        },
      );

      final mapa = r as Map;
      final itens = (mapa['itens'] as List? ?? []).cast<Map<String, dynamic>>();

      if (itens.isNotEmpty) await local.salvarProdutos(itens);

      feitos += itens.length;
      aoPagina?.call(feitos);
      aoProgredir?.call(
        SyncProgress('Produtos', feitos, desde == null ? _totalProdutos : null),
      );

      cursor = mapa['proximo'] == null
          ? null
          : int.tryParse(mapa['proximo'].toString());

      if (cursor == null) break;
    }
  }

  Future<void> _estoque({
    required int codemp,
    void Function(SyncProgress)? aoProgredir,
  }) async {
    int? prod;
    int? locl;
    var feitos = 0;
    var limpou = false;

    while (true) {
      final r = await restClient.get(
        '/sync/estoque',
        queryParameters: {
          'codemp': codemp,
          'limit': 5000,
          if (prod != null) 'depois_de_prod': prod,
          if (locl != null) 'depois_de_local': locl,
        },
      );

      final mapa = r as Map;
      final itens = (mapa['itens'] as List? ?? []).cast<Map<String, dynamic>>();

      // Só limpa o estoque antigo depois que a 1ª página chega: se cair sem
      // rede antes disso, o vendedor não fica sem o saldo que já tinha.
      if (!limpou) {
        await local.limparEstoque();
        limpou = true;
      }

      if (itens.isNotEmpty) await local.salvarEstoque(itens);

      feitos += itens.length;
      aoProgredir?.call(SyncProgress('Estoque', feitos, _totalEstoque));

      final proximo = mapa['proximo'] as Map?;
      if (proximo == null) break;

      prod = int.tryParse(proximo['codprod'].toString());
      locl = int.tryParse(proximo['codlocal'].toString());
    }
    await local.marcarSync('ultimo_estoque', DateTime.now().toIso8601String());
  }

  /// O ERP espera `YYYY-MM-DD HH:MM:SS`; o Dart grava ISO com `T`.
  String _paraOracle(String iso) =>
      DateTime.parse(iso).toLocal().toIso8601String().substring(0, 19).replaceFirst('T', ' ');

  Future<DateTime?> ultimaCarga() async {
    final v = await local.lerSync('ultima_carga');
    return v == null ? null : DateTime.tryParse(v);
  }
}
