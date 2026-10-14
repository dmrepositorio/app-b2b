import 'package:contentful_api/core/model/mapping/mapping_entrys.dart';
import 'package:contentful_api/modules/content/data/models/banner_model.dart';

class CarouselProductModel {
  CarouselProductModel({this.promotion});

  final Promotion? promotion;

  factory CarouselProductModel.fromEntry(Entry entry, Promotion promotion) {
    return CarouselProductModel(promotion: promotion);
  }
}
