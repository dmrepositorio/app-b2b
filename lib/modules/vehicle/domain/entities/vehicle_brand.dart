import 'package:equatable/equatable.dart';

class VehicleBrand extends Equatable {
  final int id;
  final String name;
  final int lineId;
  final int brandLineId;

  const VehicleBrand({
    required this.id,
    required this.name,
    required this.lineId,
    required this.brandLineId,
  });

  @override
  List<Object?> get props => [id, name, lineId, brandLineId];
}
