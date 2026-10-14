// Project imports:
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/product/domain/entities/promotion.dart';

class PromotionModel extends Promotion {
  const PromotionModel({
    num? promotionId,
    num? companyPromotionId,
    String? motivePromotion,
    DateTime? startPromotion,
    DateTime? endPromotion,
  }) : super(
          promotionId: promotionId,
          companyPromotionId: companyPromotionId,
          motivePromotion: motivePromotion,
          startPromotion: startPromotion,
          endPromotion: endPromotion,
        );

  factory PromotionModel.fromJson({required Map<String, dynamic> json}) {
    return PromotionModel(
      promotionId: num.tryParse(json['codigo'].toString()),
      companyPromotionId: num.tryParse(json['codemp'].toString()),
      motivePromotion: json['motivo'],
      startPromotion: json['inicio'] != null
          ? Helpers.stringToDateTime(json['inicio'], withTime: true)
          : null,
      endPromotion: json['fim'] != null
          ? Helpers.stringToDateTime(json['fim'], withTime: true)
          : null,
    );
  }

  factory PromotionModel.fromEntity({required Promotion promotion}) {
    return PromotionModel(
      promotionId: promotion.promotionId,
      companyPromotionId: promotion.companyPromotionId,
      motivePromotion: promotion.motivePromotion,
      startPromotion: promotion.startPromotion,
      endPromotion: promotion.endPromotion,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'codigo': promotionId,
      'codemp': companyPromotionId,
      'motivo': motivePromotion,
      'inicio': Helpers.dateTimeToString(startPromotion, withTime: true),
      'fim': Helpers.dateTimeToString(endPromotion, withTime: true),
    };
  }
}
