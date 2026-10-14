// Project imports:
import 'package:app_jspecas/modules/address/domain/entities/city.dart';

class CityModel extends City {
  const CityModel({
    required num id,
    required String name,
    required num federalUnitId,
    String? latitude,
    String? longitude,
  }) : super(
          id: id,
          name: name,
          federalUnitId: federalUnitId,
          latitude: latitude,
          longitude: longitude,
        );

  factory CityModel.fromJson({required Map<String, dynamic> json}) {
    return CityModel(
      id: num.parse(json['codcid'].toString()),
      name: json['nomecid'],
      federalUnitId: num.parse(json['uf'].toString()),
      latitude: json['latitude'],
      longitude: json['longitude'],
    );
  }

  factory CityModel.fromEntity({required City entity}) {
    return CityModel(
      id: entity.id,
      name: entity.name,
      federalUnitId: entity.federalUnitId,
      latitude: entity.latitude,
      longitude: entity.longitude,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'codcid': id,
      'nome': name,
      'uf': federalUnitId,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  CityModel copyWith({
    num? id,
    String? name,
    num? federalUnitId,
    String? latitude,
    String? longitude,
  }) {
    return CityModel(
      id: id ?? this.id,
      name: name ?? this.name,
      federalUnitId: federalUnitId ?? this.federalUnitId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}
