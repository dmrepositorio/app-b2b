// Package imports:
import 'package:equatable/equatable.dart';

class OrderItemResult extends Equatable {
  final int orderId;
  final int sequence;

  const OrderItemResult({
    required this.orderId,
    required this.sequence,
  });

  @override
  List<Object?> get props => [
        orderId,
        sequence,
      ];
}
