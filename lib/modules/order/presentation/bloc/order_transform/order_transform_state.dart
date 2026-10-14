import 'package:equatable/equatable.dart';

abstract interface class OrderTransformState extends Equatable {}

class OrderTransformInitial extends OrderTransformState {
  @override
  List<Object?> get props => [];
}

class OrderTransformLoading extends OrderTransformState {
  final bool force;

  OrderTransformLoading({this.force = false});
  @override
  List<Object?> get props => [force];
}

class OrderTransformLoaded extends OrderTransformState {
  final num? orderId;
  final num? transformedId;

  OrderTransformLoaded({this.orderId, this.transformedId});

  @override
  List<Object?> get props => [orderId, transformedId];
}

class OrderTransformError extends OrderTransformState {
  final String message;

  OrderTransformError({required this.message});

  @override
  List<Object?> get props => [message];
}

class OrderTransformItemAdded extends OrderTransformState {
  OrderTransformItemAdded();

  @override
  List<Object?> get props => [];
}

class OrderTransformItemRemoved extends OrderTransformState {
  OrderTransformItemRemoved();

  @override
  List<Object?> get props => [];
}

class OrderTransformItemUpdated extends OrderTransformState {
  OrderTransformItemUpdated();

  @override
  List<Object?> get props => [];
}
