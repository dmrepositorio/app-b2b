// Project imports:
import 'package:app_jspecas/modules/stock/data/datasources/stock_datasource.dart';

/// Saldo ao vivo das páginas da tela Produtos e da busca do carrinho.
///
/// Uma rotina só, e um cache só, para as duas telas mostrarem o mesmo estoque.
///
/// - Página que veio da API online já traz o saldo (`GET /products` calcula o
///   `disponivel` com a mesma soma do `GET /products/:codprod`): não busca de
///   novo, só guarda no cache.
/// - Página do catálogo do aparelho busca item a item, em lotes, mas só o que
///   não está no cache e o que não está em voo.
/// - Sem rede o item fica com o saldo do aparelho.
///
/// A API não tem rota de saldo em lote; com ela, os lotes viram uma chamada só.
class SaldoAoVivo {
  /// Curta para o saldo não envelhecer enquanto o vendedor está com o
  /// cliente, e longa o bastante para cobrir rolar para cima e para baixo,
  /// refazer a busca e as recargas da vitrine durante a sincronização.
  static const validadePadrao = Duration(minutes: 3);

  final Duration validade;
  final int lote;
  final DateTime Function() _agora;

  final Map<(int, int), ({double saldo, DateTime em})> _cache = {};
  final Map<(int, int), Future<double?>> _emVoo = {};

  SaldoAoVivo({
    this.validade = validadePadrao,
    this.lote = 8,
    DateTime Function()? agora,
  }) : _agora = agora ?? DateTime.now;

  /// Compartilhado pelas telas: sair de Produtos e abrir o carrinho não
  /// pede de novo o que acabou de chegar.
  static final instancia = SaldoAoVivo();

  /// O saldo que a tela mostra para o produto: soma dos locais, como o
  /// detalhe; sem local com saldo, o total do produto.
  static Future<double> doDetalhe(
    StockDatasource api, {
    required int codprod,
    required int codemp,
  }) async {
    final d = await api.byCode(codprod: codprod, codemp: codemp);
    final soma = d.locais.fold<double>(0, (a, l) => a + l.disponivel);
    return soma > 0 ? soma : d.disponivel;
  }

  /// Entrega à tela, por `aplicar`, o saldo de cada item da página.
  ///
  /// `ativo` é consultado antes de cada lote: quando a tela sai, os lotes que
  /// faltam não são enviados.
  Future<void> hidratar({
    required List<StockProduct> pagina,
    required int codemp,
    required bool jaVeioComSaldo,
    required Future<double> Function(int codprod) buscar,
    required bool Function() ativo,
    required void Function(Map<int, double> saldos) aplicar,
  }) async {
    if (pagina.isEmpty || !ativo()) return;

    if (jaVeioComSaldo) {
      final agora = _agora();
      for (final p in pagina) {
        _cache[(codemp, p.codprod)] = (saldo: p.disponivel, em: agora);
      }
      aplicar({for (final p in pagina) p.codprod: p.disponivel});
      return;
    }

    final conhecidos = <int, double>{};
    final faltam = <int>[];
    for (final id in {for (final p in pagina) p.codprod}) {
      final s = _doCache(codemp, id);
      if (s != null) {
        conhecidos[id] = s;
      } else {
        faltam.add(id);
      }
    }
    if (conhecidos.isNotEmpty) aplicar(conhecidos);

    for (var i = 0; i < faltam.length; i += lote) {
      if (!ativo()) return;
      final fatia = faltam.sublist(
        i,
        i + lote > faltam.length ? faltam.length : i + lote,
      );
      final saldos = await Future.wait(
        fatia.map((id) => _buscarUmaVez(codemp, id, buscar)),
      );
      if (!ativo()) return;
      final chegaram = <int, double>{
        for (var j = 0; j < fatia.length; j++)
          if (saldos[j] case final s?) fatia[j]: s,
      };
      if (chegaram.isNotEmpty) aplicar(chegaram);
    }
  }

  double? _doCache(int codemp, int codprod) {
    final c = _cache[(codemp, codprod)];
    if (c == null) return null;
    if (_agora().difference(c.em) >= validade) {
      _cache.remove((codemp, codprod));
      return null;
    }
    return c.saldo;
  }

  /// Duas telas (ou duas páginas) pedindo o mesmo produto ao mesmo tempo
  /// esperam a mesma requisição.
  Future<double?> _buscarUmaVez(
    int codemp,
    int codprod,
    Future<double> Function(int codprod) buscar,
  ) {
    final chave = (codemp, codprod);
    final emVoo = _emVoo[chave];
    if (emVoo != null) return emVoo;

    final f = () async {
      try {
        final s = await buscar(codprod);
        _cache[chave] = (saldo: s, em: _agora());
        return s;
      } catch (_) {
        return null; // sem rede: fica o saldo do aparelho
      }
    }();
    _emVoo[chave] = f;
    f.whenComplete(() => _emVoo.remove(chave));
    return f;
  }
}
