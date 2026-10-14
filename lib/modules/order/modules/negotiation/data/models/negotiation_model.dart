// Project imports:
import 'package:app_jspecas/modules/order/modules/negotiation/domain/entities/negotiation.dart';

// ignore: must_be_immutable
class NegotiationModel extends Negotiation {
  const NegotiationModel({
    required num negotiationId,
    required String description,
    required num subNegotiationId,
    required String subNegotiationDescription,
  }) : super(
          negotiationId: negotiationId,
          description: description,
          subNegotiationId: subNegotiationId,
          subNegotiationDescription: subNegotiationDescription,
        );

  factory NegotiationModel.fromJson({required Map<String, dynamic> json}) {
    return NegotiationModel(
      negotiationId: num.parse(json['codtipvenda'].toString()),
      description: json['negociacao'] ?? '',
      subNegotiationId: num.parse(json['subtipovenda'].toString()),
      subNegotiationDescription: json['descsubtipovenda'] ?? '',
    );
  }

  factory NegotiationModel.fromEntity({required Negotiation entity}) {
    return NegotiationModel(
      negotiationId: entity.negotiationId,
      description: entity.description,
      subNegotiationId: entity.subNegotiationId,
      subNegotiationDescription: entity.subNegotiationDescription,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'codtipvenda': negotiationId,
      'negociacao': description,
      'subtipovenda': subNegotiationId,
      'descsubtipovenda': subNegotiationDescription,
    };
  }

  @override
  String toString() {
    return 'NegotiationModel(negotiationId: $negotiationId, description: $description, subNegotiationId: $subNegotiationId, subNegotiationDescription: $subNegotiationDescription)';
  }
}
