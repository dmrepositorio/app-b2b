// Dart imports:
import 'dart:math';

// Package imports:
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Rascunho de pedido guardado no aparelho.
///
/// Fica em banco separado do catálogo de propósito: apagar os dados baixados
/// não pode levar junto pedido que o vendedor montou e ainda não enviou.
class DraftOrder {
  final String uuid;
  final int? codparc;
  final String? nomeparc;
  final int? codtipvenda;
  final String? pagamento;
  final double frete;
  final int codemp;
  final int codvend;

  /// Transportadora escolhida no pedido. Nula = a do cadastro do cliente,
  /// que é o que o ERP usa quando ela não vai no envio.
  final int? codparctransp;
  final String? nometransp;

  /// CIF/FOB da entrega escolhida (`C`, `F`, `S`, `R`), para o rodapé dizer
  /// quem paga o frete. Nulo = sem escolha.
  final String? ciffob;

  /// Endereço de entrega salvo do cliente (contato no ERP). Nulo = o endereço
  /// do cadastro. A cidade dele decide as transportadoras e o frete.
  final int? codcontatoEntrega;
  final String? enderecoEntrega;
  final int? codcidEntrega;
  final String? cidadeEntrega;

  /// Pedido principal: preenchido, este rascunho é complemento dele e herda
  /// endereço e transportadora (travados na tela).
  final int? nunotaPrincipal;

  /// Marca no pedido que ainda vem complemento (para a logística).
  final bool aguardaComplemento;

  /// Observação livre do pedido (TGFCAB.AD_OBSPED, até 3900 caracteres).
  final String? observacao;

  /// Sobe a cada envio: é o que autoriza a API a refazer o pedido no ERP em
  /// vez de devolver o que já existe.
  final int revisao;

  final DateTime atualizadoEm;
  final List<DraftItem> itens;

  const DraftOrder({
    required this.uuid,
    this.codparc,
    this.nomeparc,
    this.codtipvenda,
    this.pagamento,
    this.frete = 0,
    required this.codemp,
    required this.codvend,
    this.codparctransp,
    this.nometransp,
    this.ciffob,
    this.codcontatoEntrega,
    this.enderecoEntrega,
    this.codcidEntrega,
    this.cidadeEntrega,
    this.nunotaPrincipal,
    this.aguardaComplemento = false,
    this.observacao,
    this.revisao = 0,
    required this.atualizadoEm,
    this.itens = const [],
  });

  double get totalItens => itens.fold(0.0, (soma, i) => soma + i.total);

  /// Entrega em endereço salvo exige a transportadora daquela cidade: a do
  /// cadastro do cliente pode nem atender (a API recusa sem ela).
  bool get podeEnviar =>
      codparc != null &&
      codtipvenda != null &&
      itens.isNotEmpty &&
      // Complemento herda a transportadora do principal na API.
      (codcontatoEntrega == null ||
          codparctransp != null ||
          nunotaPrincipal != null);
}

class DraftItem {
  final int codprod;
  final String descricao;
  final String? referencia;
  final int quantidade;

  /// Preço já na tabela do cliente.
  final double valorUnitario;

  /// Preço da tabela base, de onde `valorUnitario` deriva. Guardado para
  /// trocar de cliente recalcular sem voltar ao catálogo.
  final double precoBase;

  /// Múltiplo de venda do produto. O ERP recusa quantidade que não seja
  /// múltipla, então os botões andam de tantos em tantos.
  final int agrupamentoMinimo;

  /// Unidade em que `quantidade`, `valorUnitario` e `precoBase` estão (CX,
  /// PT...). Nula em item antigo = unidade padrão do produto.
  final String? codvol;

  /// Preço unitário combinado pelo vendedor, na unidade do item (`codvol`).
  /// Nulo = o preço do ERP. Vai no envio como `preco_ajustado`.
  final double? precoAjustado;

  const DraftItem({
    required this.codprod,
    required this.descricao,
    this.referencia,
    required this.quantidade,
    required this.valorUnitario,
    this.precoBase = 0,
    this.agrupamentoMinimo = 1,
    this.codvol,
    this.precoAjustado,
  });

  double get total => quantidade * (precoAjustado ?? valorUnitario);

  DraftItem comQuantidade(int nova) => _copia(quantidade: nova);

  /// Nulo volta ao preço do ERP.
  DraftItem comPrecoAjustado(double? preco) => DraftItem(
        codprod: codprod,
        descricao: descricao,
        referencia: referencia,
        quantidade: quantidade,
        valorUnitario: valorUnitario,
        precoBase: precoBase,
        agrupamentoMinimo: agrupamentoMinimo,
        codvol: codvol,
        precoAjustado: preco,
      );

  /// Preço que o ERP cobra na unidade do item: o da tabela do cliente mais
  /// o juro da negociação (343: 5,0584 × 1,03 = 5,2102). É a referência do
  /// ajuste — a API compara com ele.
  double precoErp(double juroNoPreco) =>
      valorUnitario * (1 + juroNoPreco / 100);

  /// Efeito do preço ajustado sobre a referência: `desconto` em % quando
  /// abaixo, `excedente` em R$ por unidade quando acima. Os dois nulos sem
  /// ajuste ou com diferença menor que meio centavo (a API ignora).
  ({double? desconto, double? excedente}) efeitoDoAjuste(double referencia) {
    final preco = precoAjustado;
    if (preco == null ||
        referencia <= 0 ||
        (preco - referencia).abs() < 0.005) {
      return (desconto: null, excedente: null);
    }
    if (preco > referencia) {
      return (desconto: null, excedente: preco - referencia);
    }
    return (desconto: (1 - preco / referencia) * 100, excedente: null);
  }

  /// Repreça pela tabela do cliente: base x (1 + percentual/100), o mesmo
  /// cálculo que o `SNK_PRECO` faz no ERP.
  DraftItem comPercentual(double? percentual) => _copia(
        valorUnitario: precoBase == 0
            ? valorUnitario
            : (percentual == null
                ? precoBase
                : precoBase * (1 + percentual / 100)),
      );

  DraftItem _copia({int? quantidade, double? valorUnitario}) => DraftItem(
        codprod: codprod,
        descricao: descricao,
        referencia: referencia,
        quantidade: quantidade ?? this.quantidade,
        valorUnitario: valorUnitario ?? this.valorUnitario,
        precoBase: precoBase,
        agrupamentoMinimo: agrupamentoMinimo,
        codvol: codvol,
        precoAjustado: precoAjustado,
      );
}

/// Desconto passa do que a negociação aceita sem liberação? Trunca em duas
/// casas antes de comparar, como a API. Limite nulo = não sabido, sem aviso.
bool descontoPassaDoLimite(double desconto, double? limite) =>
    limite != null && (desconto * 100).truncate() / 100 > limite;

/// Onde os rascunhos ficam. Toda edição escreve aqui na hora: é banco local,
/// custa milissegundos, e é o que faz a tela responder sem rede.
class DraftLocalDatasource {
  static const _versao = 9;
  static const _arquivo = 'pedidos.db';

  Database? _db;

  /// Chave de idempotência do envio. Relógio + aleatório bastam: ela só
  /// precisa não repetir entre os rascunhos deste aparelho, e a API a usa
  /// para reconhecer reenvio do mesmo pedido.
  static String _novoUuid() {
    final acaso = Random();
    final sufixo = List.generate(4, (_) => acaso.nextInt(0x10000))
        .map((n) => n.toRadixString(16).padLeft(4, '0'))
        .join();

    return '${DateTime.now().microsecondsSinceEpoch.toRadixString(16)}-$sufixo';
  }

  Future<Database> get _banco async => _db ??= await _abrir();

  Future<Database> _abrir() async {
    final caminho = p.join(await getDatabasesPath(), _arquivo);

    return openDatabase(
      caminho,
      version: _versao,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE rascunhos (
            uuid          TEXT PRIMARY KEY,
            codparc       INTEGER,
            nomeparc      TEXT,
            codtipvenda   INTEGER,
            pagamento     TEXT,
            vlrfrete      REAL NOT NULL DEFAULT 0,
            codemp        INTEGER NOT NULL,
            codvend       INTEGER NOT NULL,
            codparctransp INTEGER,
            nometransp    TEXT,
            ciffob        TEXT,
            codcontato_entrega INTEGER,
            endereco_entrega   TEXT,
            codcid_entrega     INTEGER,
            cidade_entrega     TEXT,
            nunota_principal   INTEGER,
            aguarda_complemento INTEGER NOT NULL DEFAULT 0,
            observacao    TEXT,
            revisao       INTEGER NOT NULL DEFAULT 0,
            atualizado_em TEXT NOT NULL
          )
        ''');

        // PK composta com CODPROD: o ERP recusa o pedido inteiro se o mesmo
        // produto aparecer duas vezes (TRG_COMPOUND_PRODREP_TGFITE). Aqui o
        // banco não deixa nem chegar lá — reincluir vira soma de quantidade.
        await db.execute('''
          CREATE TABLE rascunho_itens (
            uuid               TEXT NOT NULL,
            codprod            INTEGER NOT NULL,
            descricao          TEXT,
            referencia         TEXT,
            quantidade         INTEGER NOT NULL,
            valor_unitario     REAL NOT NULL DEFAULT 0,
            preco_base         REAL NOT NULL DEFAULT 0,
            agrupamento_minimo INTEGER NOT NULL DEFAULT 1,
            codvol             TEXT,
            preco_ajustado     REAL,
            PRIMARY KEY (uuid, codprod)
          )
        ''');
      },
      // Rascunho é dado do vendedor, não cache: aqui a coluna nova entra por
      // ALTER, nunca recriando a tabela.
      onUpgrade: (db, anterior, __) async {
        if (anterior < 2) {
          await db.execute(
            'ALTER TABLE rascunho_itens ADD COLUMN preco_base REAL NOT NULL '
            'DEFAULT 0',
          );
        }
        if (anterior < 3) {
          await db.execute(
            'ALTER TABLE rascunhos ADD COLUMN codparctransp INTEGER',
          );
          await db.execute('ALTER TABLE rascunhos ADD COLUMN nometransp TEXT');
        }
        if (anterior < 4) {
          await db.execute('ALTER TABLE rascunhos ADD COLUMN ciffob TEXT');
        }
        if (anterior < 5) {
          for (final coluna in [
            'codcontato_entrega INTEGER',
            'endereco_entrega TEXT',
            'codcid_entrega INTEGER',
            'cidade_entrega TEXT',
          ]) {
            await db.execute('ALTER TABLE rascunhos ADD COLUMN $coluna');
          }
        }
        if (anterior < 6) {
          await db.execute(
              'ALTER TABLE rascunhos ADD COLUMN nunota_principal INTEGER');
          await db.execute('ALTER TABLE rascunhos ADD COLUMN '
              'aguarda_complemento INTEGER NOT NULL DEFAULT 0');
        }
        if (anterior < 7) {
          await db.execute('ALTER TABLE rascunho_itens ADD COLUMN codvol TEXT');
        }
        if (anterior < 8) {
          await db.execute(
              'ALTER TABLE rascunho_itens ADD COLUMN preco_ajustado REAL');
        }
        if (anterior < 9) {
          await db.execute('ALTER TABLE rascunhos ADD COLUMN observacao TEXT');
        }
      },
    );
  }

  Future<DraftOrder> criar({
    required int codemp,
    required int codvend,
    List<DraftItem> itens = const [],
    int? codparc,
    String? nomeparc,
  }) async {
    final db = await _banco;
    final rascunho = DraftOrder(
      uuid: _novoUuid(),
      codparc: codparc,
      nomeparc: nomeparc,
      codemp: codemp,
      codvend: codvend,
      atualizadoEm: DateTime.now(),
      itens: itens,
    );

    await db.insert('rascunhos', _paraLinha(rascunho));
    for (final item in itens) {
      await db.insert('rascunho_itens', _itemParaLinha(rascunho.uuid, item));
    }

    return rascunho;
  }

  /// Pedido do cliente depois do check-in: o rascunho aberto mais recente
  /// dele, ou um novo já com o cliente escolhido — o vendedor chega ao
  /// cliente e já está no pedido dele, sem procurar de novo.
  Future<DraftOrder> doCliente({
    required int codparc,
    required String nomeparc,
    required int codemp,
    required int codvend,
  }) async {
    final abertos = await listar();
    for (final r in abertos) {
      if (r.codparc == codparc) return r;
    }

    return criar(
      codemp: codemp,
      codvend: codvend,
      codparc: codparc,
      nomeparc: nomeparc,
    );
  }

  Future<List<DraftOrder>> listar() async {
    final db = await _banco;
    final linhas = await db.query('rascunhos', orderBy: 'atualizado_em desc');

    return Future.wait(linhas.map((l) async {
      final uuid = l['uuid'] as String;
      return _daLinha(l, await _itens(uuid));
    }));
  }

  Future<DraftOrder?> porUuid(String uuid) async {
    final db = await _banco;
    final r = await db.query('rascunhos', where: 'uuid = ?', whereArgs: [uuid]);
    if (r.isEmpty) return null;

    return _daLinha(r.first, await _itens(uuid));
  }

  /// Grava cabeçalho e itens. Chamada a cada mexida na tela — por isso é uma
  /// transação só, e não uma escrita por campo.
  Future<void> salvar(DraftOrder rascunho) async {
    final db = await _banco;
    final batch = db.batch();

    batch.insert(
      'rascunhos',
      _paraLinha(rascunho),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    batch.delete('rascunho_itens', where: 'uuid = ?', whereArgs: [rascunho.uuid]);
    for (final item in rascunho.itens) {
      batch.insert('rascunho_itens', _itemParaLinha(rascunho.uuid, item));
    }

    await batch.commit(noResult: true);
  }

  Future<void> remover(String uuid) async {
    final db = await _banco;
    await db.delete('rascunho_itens', where: 'uuid = ?', whereArgs: [uuid]);
    await db.delete('rascunhos', where: 'uuid = ?', whereArgs: [uuid]);
  }

  Future<List<DraftItem>> _itens(String uuid) async {
    final db = await _banco;
    final linhas = await db.query(
      'rascunho_itens',
      where: 'uuid = ?',
      whereArgs: [uuid],
      orderBy: 'codprod',
    );

    return linhas
        .map((l) => DraftItem(
              codprod: l['codprod'] as int,
              descricao: (l['descricao'] as String?) ?? '',
              referencia: l['referencia'] as String?,
              quantidade: l['quantidade'] as int,
              valorUnitario: (l['valor_unitario'] as num?)?.toDouble() ?? 0,
              precoBase: (l['preco_base'] as num?)?.toDouble() ?? 0,
              agrupamentoMinimo: (l['agrupamento_minimo'] as int?) ?? 1,
              codvol: l['codvol'] as String?,
              precoAjustado: (l['preco_ajustado'] as num?)?.toDouble(),
            ))
        .toList();
  }

  Map<String, Object?> _paraLinha(DraftOrder r) => {
        'uuid': r.uuid,
        'codparc': r.codparc,
        'nomeparc': r.nomeparc,
        'codtipvenda': r.codtipvenda,
        'pagamento': r.pagamento,
        'vlrfrete': r.frete,
        'codemp': r.codemp,
        'codvend': r.codvend,
        'codparctransp': r.codparctransp,
        'nometransp': r.nometransp,
        'ciffob': r.ciffob,
        'codcontato_entrega': r.codcontatoEntrega,
        'endereco_entrega': r.enderecoEntrega,
        'codcid_entrega': r.codcidEntrega,
        'cidade_entrega': r.cidadeEntrega,
        'nunota_principal': r.nunotaPrincipal,
        'aguarda_complemento': r.aguardaComplemento ? 1 : 0,
        'observacao': r.observacao,
        'revisao': r.revisao,
        'atualizado_em': DateTime.now().toIso8601String(),
      };

  Map<String, Object?> _itemParaLinha(String uuid, DraftItem i) => {
        'uuid': uuid,
        'codprod': i.codprod,
        'descricao': i.descricao,
        'referencia': i.referencia,
        'quantidade': i.quantidade,
        'valor_unitario': i.valorUnitario,
        'preco_base': i.precoBase,
        'agrupamento_minimo': i.agrupamentoMinimo,
        'codvol': i.codvol,
        'preco_ajustado': i.precoAjustado,
      };

  DraftOrder _daLinha(Map<String, Object?> l, List<DraftItem> itens) =>
      DraftOrder(
        uuid: l['uuid'] as String,
        codparc: l['codparc'] as int?,
        nomeparc: l['nomeparc'] as String?,
        codtipvenda: l['codtipvenda'] as int?,
        pagamento: l['pagamento'] as String?,
        frete: (l['vlrfrete'] as num?)?.toDouble() ?? 0,
        codemp: l['codemp'] as int,
        codvend: l['codvend'] as int,
        codparctransp: l['codparctransp'] as int?,
        nometransp: l['nometransp'] as String?,
        ciffob: l['ciffob'] as String?,
        codcontatoEntrega: l['codcontato_entrega'] as int?,
        enderecoEntrega: l['endereco_entrega'] as String?,
        codcidEntrega: l['codcid_entrega'] as int?,
        cidadeEntrega: l['cidade_entrega'] as String?,
        nunotaPrincipal: l['nunota_principal'] as int?,
        aguardaComplemento: l['aguarda_complemento'] == 1,
        observacao: l['observacao'] as String?,
        revisao: (l['revisao'] as int?) ?? 0,
        atualizadoEm:
            DateTime.tryParse(l['atualizado_em'] as String? ?? '') ??
                DateTime.now(),
        itens: itens,
      );
}
