// Project imports:
import 'package:app_jspecas/modules/address/domain/entities/federal_unit.dart';

class FederalUnitModel extends FederalUnit {
  const FederalUnitModel({
    required num id,
    required String name,
    required String initials,
  }) : super(
          id: id,
          name: name,
          initials: initials,
        );

  factory FederalUnitModel.fromJson({required Map<String, dynamic> json}) {
    return FederalUnitModel(
      id: num.parse(json['coduf'].toString()),
      name: json['descricao'],
      initials: json['uf'],
    );
  }

  factory FederalUnitModel.fromEntity({required FederalUnit entity}) {
    return FederalUnitModel(
      id: entity.id,
      name: entity.name,
      initials: entity.initials,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'coduf': id,
      'descricao': name,
      'uf': initials,
    };
  }

  FederalUnitModel copyWith({
    num? id,
    String? name,
    String? initials,
  }) {
    return FederalUnitModel(
      id: id ?? this.id,
      name: name ?? this.name,
      initials: initials ?? this.initials,
    );
  }
}
