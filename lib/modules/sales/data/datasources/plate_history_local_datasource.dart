// Package imports:
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

// Project imports:
import 'package:app_jspecas/modules/sales/data/datasources/sales_datasource.dart';

/// Uma consulta de placa salva no aparelho.
class PlateHistoryEntry {
  final String placa;
  final String? marca;
  final String? modelo;
  final String? ano;
  final String? chassi;
  final String? marcaOrigem;
  final String? modeloOrigem;
  final DateTime consultadoEm;

  const PlateHistoryEntry({
    required this.placa,
    this.marca,
    this.modelo,
    this.ano,
    this.chassi,
    this.marcaOrigem,
    this.modeloOrigem,
    required this.consultadoEm,
  });

  bool get identificado => marca != null && modelo != null;

  String get rotulo {
    if (!identificado) return placa;
    final partes = [marca, modelo, ano].where((v) => v != null).join(' ');
    return '$placa · $partes';
  }

  Vehicle toVehicle() => Vehicle(
        placa: placa,
        marca: marca,
        modelo: modelo,
        ano: ano,
        chassi: chassi,
        marcaOrigem: marcaOrigem,
        modeloOrigem: modeloOrigem,
        cache: true,
      );

  factory PlateHistoryEntry.fromVehicle(Vehicle veiculo) => PlateHistoryEntry(
        placa: veiculo.placa,
        marca: veiculo.marca,
        modelo: veiculo.modelo,
        ano: veiculo.ano,
        chassi: veiculo.chassi,
        marcaOrigem: veiculo.marcaOrigem,
        modeloOrigem: veiculo.modeloOrigem,
        consultadoEm: DateTime.now(),
      );

  factory PlateHistoryEntry.fromRow(Map<String, Object?> row) =>
      PlateHistoryEntry(
        placa: row['placa']! as String,
        marca: row['marca'] as String?,
        modelo: row['modelo'] as String?,
        ano: row['ano'] as String?,
        chassi: row['chassi'] as String?,
        marcaOrigem: row['marca_origem'] as String?,
        modeloOrigem: row['modelo_origem'] as String?,
        consultadoEm: DateTime.fromMillisecondsSinceEpoch(
          row['consultado_em']! as int,
        ),
      );

  Map<String, Object?> toRow() => {
        'placa': placa,
        'marca': marca,
        'modelo': modelo,
        'ano': ano,
        'chassi': chassi,
        'marca_origem': marcaOrigem,
        'modelo_origem': modeloOrigem,
        'consultado_em': consultadoEm.millisecondsSinceEpoch,
      };
}

/// Histórico local de placas consultadas — evita repetir busca paga na APIBrasil.
class PlateHistoryLocalDatasource {
  static const _versao = 1;
  static const _arquivo = 'consultas_placa.db';
  static const _max = 30;

  Database? _db;

  Future<Database> get _banco async => _db ??= await _abrir();

  Future<Database> _abrir() async {
    final caminho = p.join(await getDatabasesPath(), _arquivo);

    return openDatabase(
      caminho,
      version: _versao,
      onCreate: (db, _) => _criarTabela(db),
    );
  }

  Future<void> _criarTabela(Database db) async {
    await db.execute('''
      CREATE TABLE consultas_placa (
        placa          TEXT PRIMARY KEY,
        marca          TEXT,
        modelo         TEXT,
        ano            TEXT,
        chassi         TEXT,
        marca_origem   TEXT,
        modelo_origem  TEXT,
        consultado_em  INTEGER NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_consultas_em ON consultas_placa(consultado_em DESC)',
    );
  }

  Future<void> registrar(Vehicle veiculo) async {
    final db = await _banco;
    final entrada = PlateHistoryEntry.fromVehicle(veiculo);

    await db.insert(
      'consultas_placa',
      entrada.toRow(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    await db.rawDelete('''
      DELETE FROM consultas_placa
      WHERE placa NOT IN (
        SELECT placa FROM consultas_placa
        ORDER BY consultado_em DESC
        LIMIT ?
      )
    ''', [_max]);
  }

  Future<List<PlateHistoryEntry>> listar({int limite = 15}) async {
    final db = await _banco;
    final linhas = await db.query(
      'consultas_placa',
      orderBy: 'consultado_em DESC',
      limit: limite,
    );

    return linhas.map(PlateHistoryEntry.fromRow).toList();
  }

  Future<void> limpar() async {
    final db = await _banco;
    await db.delete('consultas_placa');
  }
}
