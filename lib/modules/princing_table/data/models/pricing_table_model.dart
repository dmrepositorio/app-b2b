// Project imports:
import 'package:app_jspecas/modules/princing_table/domain/entities/pricing_table.dart';

class PricingTableModel extends PricingTable {
  const PricingTableModel({
    required num id,
    required String number,
    String? effectiveDate,
    num? percentage,
  }) : super(
          id: id,
          number: number,
          effectiveDate: effectiveDate,
          percentage: percentage,
        );

  factory PricingTableModel.fromJson({required Map<String, dynamic> json}) {
    return PricingTableModel(
      id: num.parse(json['codtab'].toString()),
      number: json['nutab'],
      effectiveDate: json['dtvigor'],
      percentage: num.tryParse(json['percentual'].toString()),
    );
  }

  factory PricingTableModel.fromEntity({required PricingTable pricingTable}) {
    return PricingTableModel(
      id: pricingTable.id,
      number: pricingTable.number,
      effectiveDate: pricingTable.effectiveDate,
      percentage: pricingTable.percentage,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'codtab': id,
      'nutab': number,
      'dtvigor': effectiveDate,
      'percentual': percentage,
    };
  }
}
