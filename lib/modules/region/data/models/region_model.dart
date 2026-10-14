// Project imports:
import 'package:app_jspecas/modules/region/domain/entities/region.dart';

class RegionModel extends Region {
  const RegionModel({
    String? id,
    String? name,
    required bool active,
    String? pricingTableId,
  }) : super(
          id: id,
          name: name,
          active: active,
          pricingTableId: pricingTableId,
        );

  factory RegionModel.fromJson({required Map<String, dynamic> json}) {
    return RegionModel(
      id: json['codreg'],
      name: json['nomereg'],
      active: json['ativa'],
      pricingTableId: json['codtab'],
    );
  }

  factory RegionModel.fromEntity({required Region region}) {
    return RegionModel(
      id: region.id,
      name: region.name,
      active: region.active,
      pricingTableId: region.pricingTableId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'codreg': id,
      'nomereg': name,
      'ativa': active,
      'codtab': pricingTableId,
    };
  }
}
