// Project imports:
import 'package:app_jspecas/modules/address/domain/entities/neighborhood.dart';

class NeighborhoodModel extends Neighborhood {
  const NeighborhoodModel({
    required num id,
    required String name,
  }) : super(
          id: id,
          name: name,
        );

  factory NeighborhoodModel.fromJson({required Map<String, dynamic> json}) {
    return NeighborhoodModel(
      id: num.parse(json['codbai'].toString()),
      name: json['nomebai'],
    );
  }

  factory NeighborhoodModel.fromEntity({required Neighborhood entity}) {
    return NeighborhoodModel(
      id: entity.id,
      name: entity.name,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'codbai': id,
      'nomebai': name,
    };
  }

  NeighborhoodModel copyWith({
    num? id,
    String? name,
  }) {
    return NeighborhoodModel(
      id: id ?? this.id,
      name: name ?? this.name,
    );
  }
}
