// Dart imports:
import 'dart:async';
import 'dart:convert';

// Package imports:
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

// Project imports:
import 'package:app_jspecas/modules/stock/data/datasources/stock_datasource.dart';

/// Catálogo offline: produtos, preço base, percentuais de tabela e estoque.
///
/// Existe porque o vendedor monta pedido na rua sem sinal — sem isso ele não
/// tem de onde tirar produto, preço nem a quantidade mínima que o ERP exige.
///
/// O preço é guardado como **base + percentual**, não um preço por cliente:
/// medido, `SNK_PRECO(23,X)/SNK_PRECO(0,X)` é 0,97 constante e a tabela 23 tem
/// `PERCENTUAL = -3`. Guardar preço por produto x tabela seriam milhões de
/// linhas; assim são 172 mil + 18.
class CatalogLocalDatasource {
  static const _versao = 9;
  static const _arquivo = 'catalogo.db';

  Database? _db;

  Future<Database> get _banco async => _db ??= await _abrir();

  Future<Database> _abrir() async {
    final caminho = p.join(await getDatabasesPath(), _arquivo);

    return openDatabase(
      caminho,
      version: _versao,
      onCreate: (db, _) => _criarTabelas(db),
      onUpgrade: (db, de, __) async {
        // `IF NOT EXISTS` cria o que falta, mas não acrescenta coluna em
        // tabela que já existe. A carteira ganhou cidade e tabela de preço,
        // então some e volta na próxima carga — é cache, não dado do
        // vendedor. Produto e estoque, que custam o minuto de download,
        // continuam onde estão.
        await db.execute('DROP TABLE IF EXISTS clientes');
        await _criarTabelas(db);

        // A busca passou a comparar sem acento. Reescreve a coluna já baixada
        // em vez de forçar a carga inteira de novo.
        if (de < 5) {
          var expr = 'busca';
          _acentos.forEach((com, sem) {
            expr = "replace($expr, '$com', '$sem')";
          });
          await db.execute('UPDATE produtos SET busca = $expr');
        }

        // Negociação ganhou a marca de Pix. ALTER e não DROP: sem a tabela o
        // vendedor fica sem forma de pagamento offline até a próxima carga;
        // assim ele só não vê o selo Pix até lá.
        if (de < 6) {
          await db.execute(
            'ALTER TABLE negociacoes ADD COLUMN pix INTEGER NOT NULL DEFAULT 0',
          );
        }

        // A busca passou a achar pelo código do fornecedor e de barras, que
        // só chegam na carga. Sem a data da última carga, o próximo
        // "Atualizar" faz a completa; até lá o catálogo antigo continua
        // funcionando offline.
        if (de < 7) {
          await db.delete('sync', where: 'chave = ?', whereArgs: ['ultima_carga']);
        }

        // Unidades de venda (CX, PT...) só chegam na carga. Mesmo esquema:
        // sem a data da última carga, o próximo "Atualizar" traz tudo; até
        // lá o produto vende só na unidade padrão.
        if (de < 8) {
          await db.execute('ALTER TABLE produtos ADD COLUMN unidades TEXT');
          await db.delete('sync', where: 'chave = ?', whereArgs: ['ultima_carga']);
        }

        // Negociação ganhou juro no preço e limites do ajuste de preço.
        // ALTER, como o Pix: até a próxima carga ficam nulos (sem juro e sem
        // aviso de limite).
        if (de < 9) {
          for (final coluna in [
            'juro_no_preco REAL',
            'desconto_maximo REAL',
            'valor_maximo REAL',
          ]) {
            await db.execute('ALTER TABLE negociacoes ADD COLUMN $coluna');
          }
        }
      },
    );
  }

  Future<void> _criarTabelas(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS produtos (
        codprod            INTEGER PRIMARY KEY,
        descrprod          TEXT,
        referencia         TEXT,
        marca              TEXT,
        unidade            TEXT,
        preco_base         REAL,
        agrupamento_minimo INTEGER,
        -- JSON com as unidades de venda (padrão + alternativas da TGFVOA).
        unidades           TEXT,
        busca              TEXT
      )
    ''');

    // `busca` é descrição+referência+marca em maiúsculas, num campo só:
    // um LIKE sobre ele resolve os três casos sem varrer três colunas.
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_produtos_busca ON produtos(busca)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_produtos_referencia ON produtos(referencia)',
    );

    await db.execute('''
      CREATE TABLE IF NOT EXISTS estoque (
        codprod   INTEGER NOT NULL,
        codlocal  INTEGER NOT NULL,
        estoque   REAL,
        reservado REAL,
        PRIMARY KEY (codprod, codlocal)
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_estoque_prod ON estoque(codprod)',
    );

    await db.execute('''
      CREATE TABLE IF NOT EXISTS tabelas_preco (
        codtab     INTEGER PRIMARY KEY,
        percentual REAL
      )
    ''');

    // Carteira do vendedor. Sem ela o pedido offline não tem para quem ser
    // feito — o cliente é obrigatório e só existia na API.
    await db.execute('''
      CREATE TABLE IF NOT EXISTS clientes (
        codparc    INTEGER PRIMARY KEY,
        nome       TEXT,
        documento  TEXT,
        codcid     INTEGER,
        codtab     INTEGER,
        -- Coordenada do endereço, para o check-in por GPS validar sem sinal.
        -- Vem do cadastro quando existe, senão geocodificada no servidor.
        latitude   REAL,
        longitude  REAL,
        busca      TEXT
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_clientes_busca ON clientes(busca)',
    );

    // Formas de pagamento. `ordem` preserva a que a API mandou: a primeira é
    // a mais usada pelo vendedor e vira a escolha padrão no pedido.
    await db.execute('''
      CREATE TABLE IF NOT EXISTS negociacoes (
        codtipvenda INTEGER PRIMARY KEY,
        descricao   TEXT,
        do_vendedor INTEGER,
        ordem       INTEGER,
        pix         INTEGER NOT NULL DEFAULT 0,
        juro_no_preco   REAL,
        desconto_maximo REAL,
        valor_maximo    REAL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS sync (
        chave TEXT PRIMARY KEY,
        valor TEXT
      )
    ''');
  }

  /// Grava uma página da carga. `batch` porque 5.000 inserts soltos levariam
  /// dezenas de segundos — em lote, uma transação só.
  Future<void> salvarProdutos(List<Map<String, dynamic>> itens) async {
    final db = await _banco;
    final batch = db.batch();

    for (final i in itens) {
      final busca = _semAcento(
        [
          i['descrprod'],
          i['referencia'],
          i['marca'],
          // Ref. do fornecedor, códigos nos fornecedores e de barras, já sem
          // pontuação — a busca online também acha por eles.
          i['codigos'],
        ].where((e) => e != null).join(' ').toUpperCase(),
      );

      batch.insert(
        'produtos',
        {
          'codprod': i['codprod'],
          'descrprod': i['descrprod'],
          'referencia': i['referencia'],
          'marca': i['marca'],
          'unidade': i['unidade'],
          'preco_base': i['preco_base'],
          'agrupamento_minimo': i['agrupamento_minimo'],
          'unidades':
              i['unidades'] == null ? null : jsonEncode(i['unidades']),
          'busca': busca,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  /// Tabela de passagem da carga de estoque. A carga vem em ~43 páginas; se
  /// gravasse direto em `estoque`, uma queda no meio deixaria o aparelho com
  /// só parte do saldo. Grava aqui e [trocarEstoque] passa tudo de uma vez.
  ///
  /// Criada na hora (`IF NOT EXISTS`), sem subir a versão do banco: o
  /// `onUpgrade` recria `clientes`, e nenhuma tabela existente é alterada.
  static const _estoqueCarga = 'estoque_carga';

  /// Começa uma carga de estoque: garante a tabela de passagem e descarta o
  /// que sobrou de uma carga que falhou antes.
  Future<void> iniciarCargaEstoque() async {
    final db = await _banco;
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_estoqueCarga (
        codprod   INTEGER NOT NULL,
        codlocal  INTEGER NOT NULL,
        estoque   REAL,
        reservado REAL,
        PRIMARY KEY (codprod, codlocal)
      )
    ''');
    await db.delete(_estoqueCarga);
  }

  /// Grava uma página da carga na tabela de passagem; `estoque` não muda.
  Future<void> salvarEstoque(List<Map<String, dynamic>> itens) async {
    final db = await _banco;
    final batch = db.batch();

    for (final i in itens) {
      batch.insert(
        _estoqueCarga,
        {
          'codprod': i['codprod'],
          'codlocal': i['codlocal'],
          'estoque': i['estoque'],
          'reservado': i['reservado'],
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  Future<void> salvarTabelas(List<Map<String, dynamic>> itens) async {
    final db = await _banco;
    final batch = db.batch();

    for (final i in itens) {
      batch.insert(
        'tabelas_preco',
        {'codtab': i['codtab'], 'percentual': i['percentual']},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  /// Carteira do vendedor. Sempre substitui inteira: são poucas centenas de
  /// linhas e assim cliente que saiu da carteira some junto.
  Future<void> salvarClientes(List<Map<String, dynamic>> itens) async {
    final db = await _banco;
    final batch = db.batch();

    batch.delete('clientes');

    for (final i in itens) {
      final busca = [
        i['nomeparc'],
        i['razaosocial'],
        i['cgc_cpf'],
      ].where((e) => e != null).join(' ').toUpperCase();

      final endereco = i['endereco'];

      batch.insert(
        'clientes',
        {
          'codparc': i['codparc'],
          'nome': i['nomeparc'] ?? i['razaosocial'],
          'documento': i['cgc_cpf'],
          // Cidade decide o frete; tabela decide o preço. Sem elas o pedido
          // offline só conseguiria mostrar valor de tabela base e frete zero.
          'codcid': endereco is Map ? endereco['codcid'] : null,
          'codtab': i['codtab'],
          'busca': busca,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  Future<void> salvarNegociacoes(List<Map<String, dynamic>> itens) async {
    final db = await _banco;
    final batch = db.batch();

    batch.delete('negociacoes');

    for (var i = 0; i < itens.length; i++) {
      batch.insert(
        'negociacoes',
        {
          'codtipvenda': itens[i]['codtipvenda'],
          'descricao': itens[i]['descricao'],
          'do_vendedor': itens[i]['do_vendedor'] == true ? 1 : 0,
          'ordem': i,
          'pix': itens[i]['pix'] == true ? 1 : 0,
          'juro_no_preco': itens[i]['juro_no_preco'],
          'desconto_maximo': itens[i]['desconto_maximo'],
          'valor_maximo': itens[i]['valor_maximo'],
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  /// Clientes salvos, filtrando por nome ou documento quando há termo.
  Future<List<Map<String, Object?>>> clientes({String? termo}) async {
    final db = await _banco;
    final limpo = termo?.trim().toUpperCase() ?? '';

    // O código (#38131) não entra em `busca`; sem o OR, buscar pelo código
    // não achava nada no aparelho.
    return db.query(
      'clientes',
      where: limpo.isEmpty
          ? null
          : 'busca LIKE ? OR CAST(codparc AS TEXT) = ?',
      whereArgs: limpo.isEmpty ? null : ['%$limpo%', limpo],
      orderBy: 'nome',
      limit: 100,
    );
  }

  Future<List<Map<String, Object?>>> negociacoes() async {
    final db = await _banco;
    // "Bom dia" não é oferecida no pedido; o filtro aqui cobre o cache de
    // antes de a API passar a cortá-las.
    return db.query(
      'negociacoes',
      where: "descricao NOT LIKE '%bom dia%'",
      orderBy: 'ordem',
    );
  }

  /// Cidade e tabela de preço do cliente, para calcular o preço offline.
  Future<Map<String, Object?>?> clientePorCodigo(int codparc) async {
    final db = await _banco;
    final r = await db.query(
      'clientes',
      where: 'codparc = ?',
      whereArgs: [codparc],
    );

    return r.isEmpty ? null : r.first;
  }

  /// Antes de uma carga completa. Não apaga o `sync` para não perder o
  /// histórico se a carga falhar no meio.
  ///
  /// `comEstoque: false` na carga completa do "Atualizar": o estoque só é
  /// trocado no fim, por [trocarEstoque], para uma queda no meio não deixar
  /// o vendedor offline com saldo 0.
  Future<void> limpar({bool comEstoque = true}) async {
    final db = await _banco;
    await db.delete('produtos');
    if (comEstoque) await db.delete('estoque');
    await db.delete('tabelas_preco');
  }

  /// Fim da carga inteira: troca todo o estoque pelo da tabela de passagem e
  /// marca `ultimo_estoque`, numa transação só. Ou entra tudo, ou fica o
  /// estoque anterior. Apagar e copiar (em vez de renomear tabelas) mantém
  /// `estoque` e o índice dela como estão. Locais que deixaram de vir da API
  /// (zerados/bloqueados) somem junto.
  Future<void> trocarEstoque({required String quando}) async {
    final db = await _banco;
    await db.transaction((txn) async {
      await txn.delete('estoque');
      await txn.execute(
        'INSERT INTO estoque (codprod, codlocal, estoque, reservado) '
        'SELECT codprod, codlocal, estoque, reservado FROM $_estoqueCarga',
      );
      await txn.delete(_estoqueCarga);
      await txn.insert(
        'sync',
        {'chave': 'ultimo_estoque', 'valor': quando},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  /// Carga que falhou: solta o que veio pela metade. `estoque` não muda.
  Future<void> descartarCargaEstoque() async {
    final db = await _banco;
    await db.execute('DELETE FROM $_estoqueCarga');
  }

  /// Zera tudo, inclusive carteira, pagamentos e a data da última carga —
  /// volta ao estado de quem nunca baixou. É o `limpar` mais a marca de
  /// sincronismo, que a carga precisa manter mas o descarte não.
  Future<void> limparTudo() async {
    final db = await _banco;
    await limpar();
    await db.delete('clientes');
    await db.delete('negociacoes');
    await db.delete('sync');
  }

  Future<void> marcarSync(String chave, String valor) async {
    final db = await _banco;
    await db.insert(
      'sync',
      {'chave': chave, 'valor': valor},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> lerSync(String chave) async {
    final db = await _banco;
    final r = await db.query('sync', where: 'chave = ?', whereArgs: [chave]);
    return r.isEmpty ? null : r.first['valor'] as String?;
  }

  Future<int> contarProdutos() async {
    final db = await _banco;
    final r = await db.rawQuery('SELECT COUNT(*) AS n FROM produtos');
    return (r.first['n'] as int?) ?? 0;
  }

  /// Percentual da tabela do cliente. Nulo quando a tabela não é derivável —
  /// aí o preço só sai online.
  Future<double?> percentualDaTabela(int codtab) async {
    final db = await _banco;
    final r = await db.query(
      'tabelas_preco',
      where: 'codtab = ?',
      whereArgs: [codtab],
    );
    if (r.isEmpty) return null;
    return (r.first['percentual'] as num?)?.toDouble();
  }

  /// Busca offline, com a mesma ordem de prioridade do servidor: código exato,
  /// referência exata, depois "contém".
  Future<List<StockProduct>> buscar({
    String? termo,
    int? depoisDe,
    double? percentual,
    int limit = 40,
    // Filtros da aba Produtos; vazio = sem filtro.
    String? marca,
    String? referencia,
    String? unidade,
  }) async {
    final db = await _banco;
    final limpo = termo?.trim().toUpperCase() ?? '';

    final where = <String>[];
    final args = <Object?>[];
    // Nível de relevância (ver o servidor): 0 = descrição começa com a 1ª
    // palavra e tem todas; 1 = descrição tem todas; 2 = só marca/referência.
    // Sem isso "chicote" listava antes as ABRAÇADEIRAs da marca TC CHICOTES.
    String? nivel;
    final nivelArgs = <Object?>[];

    if (limpo.isNotEmpty) {
      if (RegExp(r'^\d+$').hasMatch(limpo)) {
        where.add('(codprod = ? OR busca LIKE ?)');
        args..add(int.parse(limpo))..add('%$limpo%');
      } else {
        // Como no servidor e no Sankhya: cada palavra, sem acento e sem
        // conectivo, em qualquer campo (descrição, referência, marca) e em
        // qualquer ordem — "lanterna cofran" acha porque COFRAN é a marca.
        final palavras = _semAcento(limpo)
            .split(RegExp(r'\s+'))
            .where((w) => w.isNotEmpty && !_conectivos.contains(w))
            .toList();
        final termos = palavras.isEmpty ? [_semAcento(limpo)] : palavras;
        const desc = "UPPER(IFNULL(descrprod, ''))";
        final todas = termos.map((_) => '$desc LIKE ?').join(' AND ');
        nivel = 'CASE WHEN $desc LIKE ? AND $todas THEN 0 '
            'WHEN $todas THEN 1 ELSE 2 END';
        nivelArgs
          ..add('${termos.first}%')
          ..addAll(termos.map((w) => '%$w%'))
          ..addAll(termos.map((w) => '%$w%'));
        for (final w in termos) {
          // Código vem sem pontuação na carga: "0003320.40" tem que achar
          // "000332040".
          final codigo = w.replaceAll(RegExp(r'[.\-/]'), '');
          if (codigo != w && RegExp(r'\d').hasMatch(codigo)) {
            where.add('(busca LIKE ? OR busca LIKE ?)');
            args..add('%$w%')..add('%$codigo%');
          } else {
            where.add('busca LIKE ?');
            args.add('%$w%');
          }
        }
      }
    }

    for (final (coluna, valor) in [
      ('marca', marca),
      ('referencia', referencia),
      ('unidade', unidade),
    ]) {
      final v = valor?.trim().toUpperCase() ?? '';
      if (v.isEmpty) continue;
      where.add('UPPER($coluna) LIKE ?');
      args.add('%$v%');
    }

    // Com termo a ordem é a da descrição, como no ERP: "DISCO FREIO…" antes
    // de "PASTILHA FREIO (…DISCOVERY…)". O cursor segue sendo o último
    // codprod; a descrição dele desempata a página seguinte.
    final porDescricao = limpo.isNotEmpty;
    if (depoisDe != null) {
      if (porDescricao) {
        const ultima =
            "(SELECT IFNULL(descrprod, '') FROM produtos WHERE codprod = ?)";
        const depoisNaDescricao = "(IFNULL(descrprod, '') > $ultima "
            "OR (IFNULL(descrprod, '') = $ultima AND codprod > ?))";
        if (nivel != null) {
          final ultimoNivel =
              '(SELECT $nivel FROM produtos WHERE codprod = ?)';
          where.add('($nivel > $ultimoNivel OR '
              '($nivel = $ultimoNivel AND $depoisNaDescricao))');
          args
            ..addAll(nivelArgs)
            ..addAll(nivelArgs)
            ..add(depoisDe)
            ..addAll(nivelArgs)
            ..addAll(nivelArgs)
            ..add(depoisDe);
        } else {
          where.add(depoisNaDescricao);
        }
        args..add(depoisDe)..add(depoisDe)..add(depoisDe);
      } else {
        where.add('codprod > ?');
        args.add(depoisDe);
      }
    }

    final ordem = porDescricao
        ? "${nivel != null ? '$nivel, ' : ''}IFNULL(descrprod, ''), codprod"
        : 'codprod';
    final linhas = await db.rawQuery(
      'SELECT * FROM produtos'
      '${where.isEmpty ? '' : ' WHERE ${where.join(' AND ')}'}'
      ' ORDER BY $ordem LIMIT ?',
      [...args, if (nivel != null) ...nivelArgs, limit],
    );

    if (linhas.isEmpty) return [];

    final saldos = await _saldos(
      linhas.map((l) => l['codprod'] as int).toList(),
    );

    return linhas.map((l) => _paraProduto(l, saldos, percentual)).toList();
  }

  Future<StockProduct?> porCodigo(int codprod, {double? percentual}) async {
    final db = await _banco;
    final r = await db.query(
      'produtos',
      where: 'codprod = ?',
      whereArgs: [codprod],
    );
    if (r.isEmpty) return null;

    final saldos = await _saldos([codprod]);
    return _paraProduto(r.first, saldos, percentual);
  }

  /// Os produtos do aparelho na ordem de `codprods`; os que não estão no
  /// catálogo baixado ficam de fora.
  Future<List<StockProduct>> porCodigos(
    List<int> codprods, {
    double? percentual,
  }) async {
    if (codprods.isEmpty) return [];

    final db = await _banco;
    final marcadores = List.filled(codprods.length, '?').join(',');
    final linhas = await db.query(
      'produtos',
      where: 'codprod IN ($marcadores)',
      whereArgs: codprods,
    );
    final saldos = await _saldos(codprods);
    final porCodigo = {for (final l in linhas) l['codprod'] as int: l};

    return [
      for (final c in codprods)
        if (porCodigo[c] != null)
          _paraProduto(porCodigo[c]!, saldos, percentual),
    ];
  }

  /// Disponível somado por produto, numa consulta só — uma por produto faria
  /// 40 consultas por página de grid.
  Future<Map<int, double>> _saldos(List<int> codprods) async {
    if (codprods.isEmpty) return {};

    final db = await _banco;
    final marcadores = List.filled(codprods.length, '?').join(',');

    final r = await db.rawQuery(
      '''SELECT codprod, SUM(estoque - COALESCE(reservado, 0)) AS disponivel
           FROM estoque WHERE codprod IN ($marcadores) GROUP BY codprod''',
      codprods,
    );

    return {
      for (final l in r)
        l['codprod'] as int: (l['disponivel'] as num?)?.toDouble() ?? 0,
    };
  }

  StockProduct _paraProduto(
    Map<String, Object?> l,
    Map<int, double> saldos,
    double? percentual,
  ) {
    final codprod = l['codprod'] as int;
    final base = (l['preco_base'] as num?)?.toDouble();

    return StockProduct(
      codprod: codprod,
      descrprod: l['descrprod'] as String?,
      referencia: l['referencia'] as String?,
      marca: l['marca'] as String?,
      unidade: l['unidade'] as String?,
      disponivel: saldos[codprod] ?? 0,
      // O preço do cliente é derivado da base pelo percentual da tabela dele.
      preco: base == null
          ? null
          : (percentual == null ? base : base * (1 + percentual / 100)),
      precoBase: base,
      agrupamentoMinimo: l['agrupamento_minimo'] as int?,
      unidades: l['unidades'] == null
          ? const []
          : unidadesDoJson(jsonDecode(l['unidades'] as String)),
    );
  }
}

const _conectivos = {'DE', 'DA', 'DO', 'DAS', 'DOS', 'E', 'COM', 'PARA'};

const _acentos = {
  'Á': 'A', 'À': 'A', 'Ã': 'A', 'Â': 'A', 'Ä': 'A',
  'É': 'E', 'È': 'E', 'Ê': 'E', 'Ë': 'E',
  'Í': 'I', 'Ì': 'I', 'Î': 'I', 'Ï': 'I',
  'Ó': 'O', 'Ò': 'O', 'Õ': 'O', 'Ô': 'O', 'Ö': 'O',
  'Ú': 'U', 'Ù': 'U', 'Û': 'U', 'Ü': 'U',
  'Ç': 'C',
};

/// Espera texto já em maiúsculas.
String _semAcento(String valor) =>
    valor.split('').map((c) => _acentos[c] ?? c).join();
