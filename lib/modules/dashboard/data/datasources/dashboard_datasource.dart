// Project imports:
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/modules/dashboard/data/datasources/goal_datasource.dart';

class DashboardPendingItem {
  final String title;
  final String subtitle;
  final int? codparc;
  final int? visitId;

  const DashboardPendingItem({
    required this.title,
    required this.subtitle,
    this.codparc,
    this.visitId,
  });

  factory DashboardPendingItem.fromJson(Map<String, dynamic> json) {
    return DashboardPendingItem(
      title: json['title']?.toString() ?? '',
      subtitle: json['subtitle']?.toString() ?? '',
      codparc: json['codparc'] == null
          ? null
          : int.tryParse(json['codparc'].toString()),
      visitId: json['visit_id'] == null
          ? null
          : int.tryParse(json['visit_id'].toString()),
    );
  }
}

class SellerDashboard {
  final int visitasAgendadas;
  final SalesGoal? meta;
  final List<DashboardPendingItem> checkups;
  final List<DashboardPendingItem> followups;

  const SellerDashboard({
    required this.visitasAgendadas,
    this.meta,
    this.checkups = const [],
    this.followups = const [],
  });

  factory SellerDashboard.fromJson(Map<String, dynamic> json) {
    final metaJson = json['meta'];
    return SellerDashboard(
      visitasAgendadas:
          int.tryParse(json['visitas_agendadas']?.toString() ?? '') ?? 0,
      meta: metaJson is Map<String, dynamic>
          ? SalesGoal.fromJson(metaJson)
          : null,
      checkups: ((json['checkups_pendentes'] as List?) ?? [])
          .map((e) => DashboardPendingItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      followups: ((json['followups_pendentes'] as List?) ?? [])
          .map((e) => DashboardPendingItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class DashboardDatasource {
  final RestClient restClient;
  final DateTime Function()? agora;

  const DashboardDatasource({required this.restClient, this.agora});

  /// Offset fixo de Brasília (UTC-3; sem horário de verão desde 2019).
  static const Duration _offsetBrasilia = Duration(hours: 3);

  /// Converte um instante para a data/hora civil em Brasília (UTC-3).
  static DateTime emBrasilia(DateTime instante) =>
      instante.toUtc().subtract(_offsetBrasilia);

  /// Formata ano e mês no contrato da API: `AAAA-MM`.
  static String formatarMesParam(DateTime mes) =>
      '${mes.year.toString().padLeft(4, '0')}-${mes.month.toString().padLeft(2, '0')}';

  /// Compara apenas ano e mês entre duas datas.
  static bool mesmoMes(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month;

  /// Busca o painel do vendedor. Para manter compatibilidade com a API
  /// publicada na loja, só envia `mes=AAAA-MM` quando [mes] for diferente
  /// do mês corrente (em Brasília, UTC-3).
  Future<SellerDashboard> bySeller(int sellerId, {DateTime? mes}) async {
    final hoje = emBrasilia((agora ?? DateTime.now)());
    final queryParameters = <String, dynamic>{'seller_id': sellerId};
    if (mes != null && !mesmoMes(mes, hoje)) {
      queryParameters['mes'] = formatarMesParam(mes);
    }

    final response = await restClient.get(
      '/dashboard/seller',
      queryParameters: queryParameters,
    );

    return SellerDashboard.fromJson(response as Map<String, dynamic>);
  }
}
