import 'package:equatable/equatable.dart';

class VehicleLine extends Equatable {
  final int id;
  final String name;

  const VehicleLine({
    required this.id,
    required this.name,
  });

  @override
  List<Object?> get props => [id, name];
}
