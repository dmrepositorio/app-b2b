import 'package:app_jspecas/modules/product/domain/entities/product.dart';
import 'package:equatable/equatable.dart';

abstract class ProductsCarouselState extends Equatable {}

class ProductsCarouselInitial extends ProductsCarouselState {
  @override
  List<Object> get props => [];
}

class ProductsCarouselLoading extends ProductsCarouselState {
  ProductsCarouselLoading();

  @override
  List<Object> get props => [];
}

class ProductsCarouselLoaded extends ProductsCarouselState {
  final List<Product> listProducts;
  ProductsCarouselLoaded({required this.listProducts});

  bool get haveProducts => listProducts.isNotEmpty;

  @override
  List<Object> get props => [listProducts];
}
