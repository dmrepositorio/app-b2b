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

  const DashboardDatasource({required this.restClient});

  Future<SellerDashboard> bySeller(int sellerId) async {
    final response = await restClient.get(
      '/dashboard/seller',
      queryParameters: {'seller_id': sellerId},
    );

    return SellerDashboard.fromJson(response as Map<String, dynamic>);
  }
}
