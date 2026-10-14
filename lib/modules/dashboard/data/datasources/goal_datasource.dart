// Project imports:
import 'package:app_jspecas/core/data/datasources/rest_client.dart';

/// Meta e realizado do mês, vindos da carga diária do ERP.
class SalesGoal {
  /// Falso quando o vendedor não tem meta cadastrada na carga. Nesse caso
  /// [meta] é zero e não faz sentido mostrar percentual.
  final bool temMeta;
  final double meta;
  final double realizado;
  final double? percentual;
  final double? falta;
  final double metaDia;
  final double vendaDia;
  final int diasRestantes;
  final double vendaMes;
  final double pedidosFaturar;
  final double devolucaoMes;

  /// Dia da carga no ERP. Nulo quando o vendedor não aparece na carga.
  /// A carga é diária, então uma data velha significa número velho.
  final DateTime? datamov;
  final DateTime? atualizadoEm;

  const SalesGoal({
    required this.temMeta,
    required this.meta,
    required this.realizado,
    this.percentual,
    this.falta,
    this.metaDia = 0,
    this.vendaDia = 0,
    this.diasRestantes = 0,
    this.vendaMes = 0,
    this.pedidosFaturar = 0,
    this.devolucaoMes = 0,
    this.datamov,
    this.atualizadoEm,
  });

  double get progresso =>
      meta <= 0 ? 0 : (realizado / meta).clamp(0.0, 1.0);

  factory SalesGoal.fromJson(Map<String, dynamic> json) {
    final datamov = json['datamov']?.toString();
    final atualizado = json['atualizado_em']?.toString();

    return SalesGoal(
      temMeta: json['tem_meta'] == true,
      meta: double.tryParse(json['meta_mes']?.toString() ?? '') ?? 0,
      realizado: double.tryParse(json['realizado_mes']?.toString() ?? '') ?? 0,
      percentual: json['percentual'] == null
          ? null
          : double.tryParse(json['percentual'].toString()),
      falta: json['falta'] == null
          ? null
          : double.tryParse(json['falta'].toString()),
      metaDia: double.tryParse(json['meta_dia']?.toString() ?? '') ?? 0,
      vendaDia: double.tryParse(json['venda_dia']?.toString() ?? '') ?? 0,
      diasRestantes:
          int.tryParse(json['dias_restantes']?.toString() ?? '') ?? 0,
      vendaMes: double.tryParse(json['venda_mes']?.toString() ?? '') ?? 0,
      pedidosFaturar:
          double.tryParse(json['pedidos_faturar']?.toString() ?? '') ?? 0,
      devolucaoMes:
          double.tryParse(json['devolucao_mes']?.toString() ?? '') ?? 0,
      datamov: datamov == null ? null : DateTime.tryParse(datamov),
      atualizadoEm:
          atualizado == null ? null : DateTime.tryParse(atualizado),
    );
  }
}

class GoalDatasource {
  final RestClient restClient;

  const GoalDatasource({required this.restClient});

  Future<SalesGoal> bySeller(int sellerId) async {
    final response = await restClient.get(
      '/dashboard/goal',
      queryParameters: {'seller_id': sellerId},
    );

    return SalesGoal.fromJson(response as Map<String, dynamic>);
  }
}
