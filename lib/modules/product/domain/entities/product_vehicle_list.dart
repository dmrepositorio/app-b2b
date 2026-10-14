import 'package:app_jspecas/modules/product/domain/entities/product_listing.dart';
import 'package:app_jspecas/modules/vehicle/domain/entities/vehicle.dart';
import 'package:equatable/equatable.dart';

class ProductVehicleList extends Equatable {
  final Vehicle vehicle;
  final List<ProductListing> products;

  const ProductVehicleList({
    required this.vehicle,
    required this.products,
  });

  @override
  List<Object?> get props => [vehicle, products];
}
