import 'package:equatable/equatable.dart';

class VehicleName extends Equatable {
  final String? name;
  final int brandId;

  const VehicleName({
    required this.name,
    required this.brandId,
  });

  @override
  List<Object?> get props => [name, brandId];
}
