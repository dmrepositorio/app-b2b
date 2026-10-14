import 'package:app_jspecas/modules/customer/domain/entities/customer_finances_graph_data.dart';

enum CustomerFinancesType {
  notDefined('notDefined'),
  toDay('Hoje'),
  overdue('Atrasado'),
  due('Vencendo');

  const CustomerFinancesType(this.name);

  final String name;

  static CustomerFinancesType fromName(String value) {
    return CustomerFinancesType.values
            .where(
              (element) => element.name == value,
            )
            .firstOrNull ??
        CustomerFinancesType.notDefined;
  }
}

class CustomerFinancesGraphDataModel extends CustomerFinancesGraphData {
  const CustomerFinancesGraphDataModel({
    required super.indicator,
    required super.value,
    required super.type,
    required super.partnerCode,
  });

  factory CustomerFinancesGraphDataModel.fromJson(Map<String, dynamic> json) {
    return CustomerFinancesGraphDataModel(
      indicator: json['indicador'],
      value: (json['valor'] as num).toDouble(),
      type: json['tipo'],
      partnerCode: json['codparc'],
    );
  }

  factory CustomerFinancesGraphDataModel.fromEntity(
      CustomerFinancesGraphData entity) {
    return CustomerFinancesGraphDataModel(
      indicator: entity.indicator,
      value: entity.value,
      type: entity.type,
      partnerCode: entity.partnerCode,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'indicador': indicator,
      'valor': value,
      'tipo': type,
      'codparc': partnerCode,
    };
  }
}
