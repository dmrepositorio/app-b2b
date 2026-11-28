// Dart imports:
import 'dart:async';

// Package imports:
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

// Project imports:
import 'package:app_jspecas/core/errors/exceptions.dart';
import 'package:app_jspecas/modules/stock/data/datasources/catalog_local_datasource.dart';
import 'package:app_jspecas/modules/stock/data/datasources/catalog_sync.dart';
import '../../customers_page_test.dart' show FakeRestClient;

import 'package:sqflite_common_ffi/sqflite_ffi.dart'
    show databaseFactoryFfi, sqfliteFfiInit;


/// `/sync/estoque` paginado por cursor, como o servidor: cada página traz o
/// `proximo` (codprod, codlocal) da seguinte, a última traz `proximo` nulo.
class _ServidorFake extends FakeRestClient {
  /// Páginas de estoque; cada linha é (codprod, codlocal, estoque).
  List<List<(int, int, double)>> paginas;

  /// Página (1-based) que cai sem rede. Nulo = nenhuma.
  int? falhaNaPagina;

  /// Segura a resposta desta página até o teste soltar.
  int? seguraPagina;
  Completer<void>? segura;

  /// Página pedida em cada chamada de estoque, na ordem.
  final paginasPedidas = <int>[];

  _ServidorFake(this.paginas);

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  }) async {
    calls.add('GET $path');
    switch (path) {
      case '/sync/tabelas-preco':
        return {'itens': <Map<String, dynamic>>[]};
      case '/sync/produtos':
        return {
          'itens': [
            for (final c in _codprods) {'codprod': c, 'descrprod': 'P$c'},
          ],
          'proximo': null,
        };
      case '/sync/estoque':
        final depoisDe = queryParameters?['depois_de_prod'] as int?;
        final pagina = depoisDe == null
            ? 1
            : paginas.indexWhere((pg) => pg.first.$1 > depoisDe) + 1;
        paginasPedidas.add(pagina);

        if (pagina == seguraPagina && segura != null) await segura!.future;
        if (pagina == falhaNaPagina) {
          throw const ServerException(
            statusCode: 0,
            title: 'Sem conexão',
            message: 'Sem conexão',
          );
        }

        final linhas = paginas[pagina - 1];
        final ultima = pagina == paginas.length;
        return {
          'itens': [
            for (final (prod, local, saldo) in linhas)
              {
                'codprod': prod,
                'codlocal': local,
                'estoque': saldo,
                'reservado': 0,
              },
          ],
          'proximo': ultima
              ? null
              : {'codprod': linhas.last.$1, 'codlocal': linhas.last.$2},
        };
    }
    throw const ServerException(statusCode: 404, title: 'Erro', message: '?');
  }

  List<int> get _codprods => {
        for (final pg in paginas)
          for (final l in pg) l.$1,
      }.toList();
}

/// Estoque novo vindo do servidor: 3 páginas, produtos 1 a 6.
List<List<(int, int, double)>> _novo() => [
      [(1, 1, 10), (2, 1, 20)],
      [(3, 1, 30), (4, 1, 40)],
      [(5, 1, 50), (6, 1, 60)],
    ];

/// Estoque que já estava no aparelho antes da carga.
const _anterior = [(1, 1, 1.0), (2, 1, 2.0), (3, 1, 3.0), (9, 2, 9.0)];

String _ontem() =>
    DateTime.now().subtract(const Duration(days: 1)).toIso8601String();

bool _ehHoje(String? iso) {
  final d = iso == null ? null : DateTime.tryParse(iso);
  final h = DateTime.now();
  return d != null && d.year == h.year && d.month == h.month && d.day == h.day;
}

void main() {
  late String caminho;
  late CatalogLocalDatasource local;
  late List<Object> erros;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    caminho = p.join(await getDatabasesPath(), 'catalogo.db');
  });

  /// Linhas de `estoque` como estão gravadas no aparelho.
  Future<List<(int, int, double)>> estoqueGravado() async {
    final db = await openDatabase(caminho);
    final r = await db.query('estoque', orderBy: 'codprod, codlocal');
    return [
      for (final l in r)
        (
          l['codprod'] as int,
          l['codlocal'] as int,
          (l['estoque'] as num).toDouble(),
        ),
    ];
  }

  /// O SQLite do teste roda em outro isolate: espera de verdade até a carga
  /// chegar onde o teste quer, em vez de só esvaziar a fila de eventos.
  Future<void> esperarPaginas(_ServidorFake servidor, List<int> paginas) async {
    for (var i = 0; i < 500; i++) {
      if (servidor.paginasPedidas.length >= paginas.length) break;
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    // Folga para uma carga atropelada (se houvesse) aparecer.
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(servidor.paginasPedidas, paginas);
  }

  CatalogSync sync(_ServidorFake servidor) => CatalogSync(
        restClient: servidor,
        local: local,
        registrarErro: (e, _) => erros.add(e),
      );

  setUp(() async {
    await databaseFactory.deleteDatabase(caminho);
    local = CatalogLocalDatasource();
    erros = [];

    // Aparelho com catálogo e o estoque de ontem.
    await local.salvarProdutos([
      for (final c in [1, 2, 3, 4, 5, 6, 9]) {'codprod': c, 'descrprod': 'P$c'},
    ]);
    await local.iniciarCargaEstoque();
    await local.salvarEstoque([
      for (final (prod, loc, saldo) in _anterior)
        {'codprod': prod, 'codlocal': loc, 'estoque': saldo, 'reservado': 0},
    ]);
    await local.trocarEstoque(quando: _ontem());
    await local.marcarSync('ultima_carga', _ontem());
  });

  tearDown(() => databaseFactory.deleteDatabase(caminho));

  group('estoque do dia (segundo plano)', () {
    for (final n in [2, 3]) {
      test('queda na página $n mantém o estoque anterior, sem lançar',
          () async {
        final servidor = _ServidorFake(_novo())..falhaNaPagina = n;
        final ultimoAntes = await local.lerSync('ultimo_estoque');

        await sync(servidor).estoqueDoDia(codemp: 1);

        expect(await estoqueGravado(), _anterior);
        expect(await local.lerSync('ultimo_estoque'), ultimoAntes);
        // O erro é registrado, não engolido.
        expect(erros, hasLength(1));
        expect(erros.single, isA<ServerException>());
      });
    }

    test('após falha, a próxima abertura tenta de novo e troca tudo',
        () async {
      final servidor = _ServidorFake(_novo())..falhaNaPagina = 2;
      await sync(servidor).estoqueDoDia(codemp: 1);
      expect(await estoqueGravado(), _anterior);

      servidor.falhaNaPagina = null;
      await sync(servidor).estoqueDoDia(codemp: 1);

      expect(await estoqueGravado(), _novo().expand((pg) => pg).toList());
      expect(_ehHoje(await local.lerSync('ultimo_estoque')), isTrue);
    });

    test('carga inteira troca todo o estoque (some o local que não veio)',
        () async {
      final servidor = _ServidorFake(_novo());

      await sync(servidor).estoqueDoDia(codemp: 1);

      expect(await estoqueGravado(), _novo().expand((pg) => pg).toList());
      expect(_ehHoje(await local.lerSync('ultimo_estoque')), isTrue);
      expect(erros, isEmpty);

      // Já rodou hoje: não baixa de novo.
      servidor.paginasPedidas.clear();
      await sync(servidor).estoqueDoDia(codemp: 1);
      expect(servidor.paginasPedidas, isEmpty);
    });
  });

  group('"Atualizar" manual', () {
    test('completa que cai no estoque mantém o estoque e mostra o erro',
        () async {
      final servidor = _ServidorFake(_novo())..falhaNaPagina = 2;

      await expectLater(
        sync(servidor).completa(codemp: 1),
        throwsA(isA<ServerException>()),
      );

      expect(await estoqueGravado(), _anterior);
      expect(_ehHoje(await local.lerSync('ultimo_estoque')), isFalse);
    });

    test('complementar que cai no estoque mantém o estoque e mostra o erro',
        () async {
      final servidor = _ServidorFake(_novo())..falhaNaPagina = 3;

      await expectLater(
        sync(servidor).complementar(codemp: 1),
        throwsA(isA<ServerException>()),
      );

      expect(await estoqueGravado(), _anterior);
      expect(_ehHoje(await local.lerSync('ultimo_estoque')), isFalse);
    });

    test('completa inteira troca todo o estoque', () async {
      final servidor = _ServidorFake(_novo());

      await sync(servidor).completa(codemp: 1);

      expect(await estoqueGravado(), _novo().expand((pg) => pg).toList());
      expect(_ehHoje(await local.lerSync('ultimo_estoque')), isTrue);
    });
  });

  group('trava comum', () {
    test('duas cargas ao mesmo tempo não se atropelam nem corrompem',
        () async {
      final servidor = _ServidorFake(_novo())
        ..seguraPagina = 2
        ..segura = Completer<void>();

      final primeira = sync(servidor).completa(codemp: 1);
      final segunda = sync(servidor).complementar(codemp: 1);
      // O estoque do dia não entra na fila de quem já está baixando.
      final doDia = sync(servidor).estoqueDoDia(codemp: 1);

      // A primeira parou na página 2; a segunda ainda não começou.
      await esperarPaginas(servidor, [1, 2]);
      // Enquanto isso, o aparelho segue com o estoque anterior.
      expect(await estoqueGravado(), _anterior);

      servidor.segura!.complete();
      await Future.wait([primeira, segunda, doDia]);

      // Uma carga por vez, cada uma inteira.
      expect(servidor.paginasPedidas, [1, 2, 3, 1, 2, 3]);
      expect(await estoqueGravado(), _novo().expand((pg) => pg).toList());
      expect(erros, isEmpty);
    });

    test('carga manual espera o estoque do dia em andamento', () async {
      final servidor = _ServidorFake(_novo())
        ..seguraPagina = 2
        ..segura = Completer<void>();

      final doDia = sync(servidor).estoqueDoDia(codemp: 1);
      await esperarPaginas(servidor, [1, 2]);
      final manual = sync(servidor).completa(codemp: 1);
      await esperarPaginas(servidor, [1, 2]);

      servidor.segura!.complete();
      await Future.wait([doDia, manual]);

      expect(servidor.paginasPedidas, [1, 2, 3, 1, 2, 3]);
      expect(await estoqueGravado(), _novo().expand((pg) => pg).toList());
    });
  });

  test('ponta a ponta: carga inicial, queda no dia seguinte, nova abertura',
      () async {
    await local.limparTudo();
    final servidor = _ServidorFake(_novo());

    // 1º uso: aparelho vazio baixa catálogo e estoque.
    await sync(servidor).cargaInicialSeVazio(codemp: 1);
    expect(await local.contarProdutos(), 6);
    final carregado = _novo().expand((pg) => pg).toList();
    expect(await estoqueGravado(), carregado);

    // Dia seguinte: o servidor mudou, mas a rede cai na página 2.
    await local.marcarSync('ultimo_estoque', _ontem());
    servidor.paginas = [
      [(1, 1, 11), (2, 1, 21)],
      [(3, 1, 31), (4, 1, 41)],
      [(5, 1, 51), (6, 1, 61)],
    ];
    servidor.falhaNaPagina = 2;
    await sync(servidor).estoqueDoDia(codemp: 1);

    // Offline, o vendedor vê o saldo de antes em todos os itens.
    expect(await estoqueGravado(), carregado);
    final produtos = await local.porCodigos([1, 2, 3, 4, 5, 6]);
    expect(produtos.map((e) => e.disponivel), [10, 20, 30, 40, 50, 60]);
    expect(erros, hasLength(1));

    // Volta a rede: a próxima abertura traz o estoque novo inteiro.
    servidor.falhaNaPagina = null;
    await sync(servidor).estoqueDoDia(codemp: 1);
    expect(await estoqueGravado(), servidor.paginas.expand((pg) => pg));
    expect(_ehHoje(await local.lerSync('ultimo_estoque')), isTrue);
  });
}
