// Package imports:
import 'package:equatable/equatable.dart';

// ignore: must_be_immutable
class Negotiation extends Equatable {
  final num negotiationId;
  final num subNegotiationId;
  final String subNegotiationDescription;
  final String description;

  const Negotiation({
    required this.negotiationId,
    required this.description,
    required this.subNegotiationId,
    required this.subNegotiationDescription,
  });

  String get compactDescription {
    if (description.length > 16 && RegExp(r'\d').hasMatch(description)) {
      return '${description.substring(0, 9)}...${description.substring(description.length - 9)}';
    }
    return description;
  }

  @override
  List<Object?> get props => [
        negotiationId,
        description,
        subNegotiationId,
        subNegotiationDescription,
      ];
}
