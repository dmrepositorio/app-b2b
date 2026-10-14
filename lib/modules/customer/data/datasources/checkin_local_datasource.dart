// Package imports:
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Um check-in feito pelo vendedor.
class Checkin {
  final int? id;
  final int codparc;
  final int codvend;
  final double latitude;
  final double longitude;
  final DateTime registradoEm;

  /// Distância até o endereço do cliente. Nula quando o cliente não tem
  /// coordenada no aparelho — aí não houve o que comparar.
  final double? distanciaMetros;

  /// Dentro do raio permitido. Falso com justificativa é visita que o vendedor
  /// registrou fora do lugar e explicou.
  final bool validado;
  final String? justificativa;

  /// Já subiu para o ERP. Enquanto for falso, existe só neste aparelho.
  final bool sincronizado;

  const Checkin({
    this.id,
    required this.codparc,
    required this.codvend,
    required this.latitude,
    required this.longitude,
    required this.registradoEm,
    this.distanciaMetros,
    required this.validado,
    this.justificativa,
    this.sincronizado = false,
  });
}

/// Check-ins guardados no aparelho até subirem para o ERP.
///
/// Banco próprio, separado do catálogo: apagar os dados baixados não pode
/// levar junto visita que o vendedor fez e ainda não sincronizou.
///
/// O registro definitivo é o do ERP (`AD_CHECKINVIDYA`) — é ele que sobrevive
/// a reinstalar o app. Aqui é só a fila de quem ainda não subiu, mais o
/// histórico para a tela mostrar sem rede.
class CheckinLocalDatasource {
  static const _versao = 1;
  static const _arquivo = 'visitas.db';

  Database? _db;

  Future<Database> get _banco async => _db ??= await _abrir();

  Future<Database> _abrir() async {
    final caminho = p.join(await getDatabasesPath(), _arquivo);

    return openDatabase(
      caminho,
      version: _versao,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE checkins (
            id               INTEGER PRIMARY KEY AUTOINCREMENT,
            codparc          INTEGER NOT NULL,
            codvend          INTEGER NOT NULL,
            latitude         REAL NOT NULL,
            longitude        REAL NOT NULL,
            registrado_em    TEXT NOT NULL,
            distancia_metros REAL,
            validado         INTEGER NOT NULL,
            justificativa    TEXT,
            sincronizado     INTEGER NOT NULL DEFAULT 0
          )
        ''');

        await db.execute(
          'CREATE INDEX idx_checkins_parc ON checkins(codparc, registrado_em)',
        );
      },
    );
  }

  Future<int> registrar(Checkin checkin) async {
    final db = await _banco;

    return db.insert('checkins', {
      'codparc': checkin.codparc,
      'codvend': checkin.codvend,
      'latitude': checkin.latitude,
      'longitude': checkin.longitude,
      'registrado_em': checkin.registradoEm.toIso8601String(),
      'distancia_metros': checkin.distanciaMetros,
      'validado': checkin.validado ? 1 : 0,
      'justificativa': checkin.justificativa,
      'sincronizado': checkin.sincronizado ? 1 : 0,
    });
  }

  /// Último check-in de cada cliente, para a lista mostrar "há N dias".
  Future<Map<int, Checkin>> ultimoPorCliente() async {
    final db = await _banco;

    final linhas = await db.rawQuery(
      '''SELECT c.* FROM checkins c
           JOIN (SELECT codparc, MAX(registrado_em) AS quando
                   FROM checkins GROUP BY codparc) u
             ON u.codparc = c.codparc AND u.quando = c.registrado_em''',
    );

    return {for (final l in linhas) l['codparc'] as int: _daLinha(l)};
  }

  Future<List<Checkin>> doCliente(int codparc, {int limit = 20}) async {
    final db = await _banco;

    final linhas = await db.query(
      'checkins',
      where: 'codparc = ?',
      whereArgs: [codparc],
      orderBy: 'registrado_em desc',
      limit: limit,
    );

    return linhas.map(_daLinha).toList();
  }

  /// Fila de subida: o que foi registrado sem sinal.
  Future<List<Checkin>> pendentes() async {
    final db = await _banco;

    final linhas = await db.query(
      'checkins',
      where: 'sincronizado = 0',
      orderBy: 'registrado_em',
    );

    return linhas.map(_daLinha).toList();
  }

  Future<void> marcarSincronizado(int id) async {
    final db = await _banco;
    await db.update(
      'checkins',
      {'sincronizado': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Substitui o histórico local pelo do ERP, que é a verdade. Os pendentes
  /// ficam: eles ainda não estão lá.
  Future<void> substituirSincronizados(List<Checkin> doServidor) async {
    final db = await _banco;
    final batch = db.batch();

    batch.delete('checkins', where: 'sincronizado = 1');

    for (final c in doServidor) {
      batch.insert('checkins', {
        'codparc': c.codparc,
        'codvend': c.codvend,
        'latitude': c.latitude,
        'longitude': c.longitude,
        'registrado_em': c.registradoEm.toIso8601String(),
        'distancia_metros': c.distanciaMetros,
        'validado': c.validado ? 1 : 0,
        'justificativa': c.justificativa,
        'sincronizado': 1,
      });
    }

    await batch.commit(noResult: true);
  }

  Checkin _daLinha(Map<String, Object?> l) => Checkin(
        id: l['id'] as int?,
        codparc: l['codparc'] as int,
        codvend: l['codvend'] as int,
        latitude: (l['latitude'] as num).toDouble(),
        longitude: (l['longitude'] as num).toDouble(),
        registradoEm: DateTime.parse(l['registrado_em'] as String),
        distanciaMetros: (l['distancia_metros'] as num?)?.toDouble(),
        validado: l['validado'] == 1,
        justificativa: l['justificativa'] as String?,
        sincronizado: l['sincronizado'] == 1,
      );
}
