// Package imports:
import 'package:equatable/equatable.dart';

class Promotion extends Equatable {
  final num? promotionId;
  final num? companyPromotionId;
  final String? motivePromotion;
  final DateTime? startPromotion;
  final DateTime? endPromotion;

  const Promotion({
    this.promotionId,
    this.companyPromotionId,
    this.motivePromotion,
    this.startPromotion,
    this.endPromotion,
  });

  bool get isEmptyPromotion => (promotionId != null &&
      companyPromotionId != null &&
      startPromotion != null &&
      endPromotion != null);

  @override
  List<Object?> get props => [
        promotionId,
        companyPromotionId,
        motivePromotion,
        startPromotion,
        endPromotion,
      ];
}
