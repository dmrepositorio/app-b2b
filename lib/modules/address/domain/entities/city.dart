// Package imports:
import 'package:equatable/equatable.dart';

class City extends Equatable {
  final num id;
  final String name;
  final num federalUnitId;
  final String? latitude;
  final String? longitude;

  const City({
    required this.id,
    required this.name,
    required this.federalUnitId,
    required this.latitude,
    required this.longitude,
  });

  const City.empty()
      : id = 0,
        name = '',
        federalUnitId = 0,
        latitude = '',
        longitude = '';

  @override
  List<Object?> get props => [id, name, federalUnitId, latitude, longitude];
}
