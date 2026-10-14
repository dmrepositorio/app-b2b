// Project imports:
import 'package:app_jspecas/core/data/datasources/rest_client.dart';

enum VisitStatus {
  scheduled('scheduled', 'Agendada'),
  done('done', 'Realizada'),
  canceled('canceled', 'Cancelada');

  final String value;
  final String label;

  const VisitStatus(this.value, this.label);

  static VisitStatus fromValue(String? value) => VisitStatus.values.firstWhere(
        (s) => s.value == value,
        orElse: () => VisitStatus.scheduled,
      );
}

class Visit {
  final int id;

  /// CODPARC quando já é cliente. Nulo = prospect.
  final int? codparc;
  final String customerName;
  final String? phone;

  /// Sempre em horário local — a API troca em UTC.
  final DateTime scheduledAt;
  final VisitStatus status;
  final String? notes;

  bool get isCustomer => codparc != null;

  const Visit({
    required this.id,
    this.codparc,
    required this.customerName,
    this.phone,
    required this.scheduledAt,
    required this.status,
    this.notes,
  });

  factory Visit.fromJson(Map<String, dynamic> json) {
    return Visit(
      id: int.parse(json['id'].toString()),
      codparc: json['codparc'] == null
          ? null
          : int.tryParse(json['codparc'].toString()),
      customerName: json['customer_name'].toString(),
      phone: json['phone'],
      scheduledAt: DateTime.parse(json['scheduled_at'].toString()).toLocal(),
      status: VisitStatus.fromValue(json['status']),
      notes: json['notes'],
    );
  }
}

class VisitDatasource {
  final RestClient restClient;

  const VisitDatasource({required this.restClient});

  Future<List<Visit>> bySeller(int sellerId, {VisitStatus? status}) async {
    final response = await restClient.get(
      '/visits',
      queryParameters: {
        'seller_id': sellerId,
        if (status != null) 'status': status.value,
      },
    );

    return (response as List)
        .map((e) => Visit.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<int> countUpcoming(int sellerId) async {
    final response = await restClient.get(
      '/visits/count',
      queryParameters: {'seller_id': sellerId},
    );

    return int.parse((response as Map)['total'].toString());
  }

  Future<Visit> create({
    required int sellerId,
    int? codparc,
    required String customerName,
    String? phone,
    required DateTime scheduledAt,
    String? notes,
  }) async {
    final response = await restClient.post(
      '/visits',
      body: {
        'seller_id': sellerId,
        if (codparc != null) 'codparc': codparc,
        'customer_name': customerName,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
        // UTC explícito: sem isso o servidor assume o fuso dele e a hora anda.
        'scheduled_at': scheduledAt.toUtc().toIso8601String(),
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      },
    );

    return Visit.fromJson(response as Map<String, dynamic>);
  }

  /// Só os campos informados são alterados.
  Future<Visit> update({
    required int id,
    int? codparc,
    String? customerName,
    String? phone,
    DateTime? scheduledAt,
    VisitStatus? status,
    String? notes,
  }) async {
    final response = await restClient.put(
      '/visits/$id',
      body: {
        if (codparc != null) 'codparc': codparc,
        if (customerName != null) 'customer_name': customerName,
        if (phone != null) 'phone': phone,
        if (scheduledAt != null)
          'scheduled_at': scheduledAt.toUtc().toIso8601String(),
        if (status != null) 'status': status.value,
        if (notes != null) 'notes': notes,
      },
    );

    return Visit.fromJson(response as Map<String, dynamic>);
  }

  Future<void> remove(int id) async {
    await restClient.delete('/visits/$id');
  }
}
