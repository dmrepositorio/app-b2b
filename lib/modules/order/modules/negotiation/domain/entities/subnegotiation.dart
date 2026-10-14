// Package imports:
import 'package:equatable/equatable.dart';

// Project imports:
import 'package:app_jspecas/modules/order/modules/negotiation/domain/entities/negotiation.dart';

// ignore: must_be_immutable
class SubNegotiation extends Equatable {
  final num subNegotiationId;
  final String description;
  List<Negotiation> negotiations;

  SubNegotiation({
    required this.subNegotiationId,
    required this.description,
    this.negotiations = const [],
  });

  @override
  List<Object?> get props => [
        subNegotiationId,
        description,
        negotiations,
      ];
}
