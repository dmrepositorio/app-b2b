import 'package:contentful_api/core/enum/destination.dart';
import 'package:contentful_api/core/model/mapping/mapping_entrys.dart';

class Promotion {
  Promotion({
    this.filterByCompany = false,
    this.filterByIds = const [],
    this.companyId = '0',
  });

  final bool filterByCompany;
  final List<String> filterByIds;
  final String companyId;

  factory Promotion.fromEntry(Entry entry) => Promotion();
}

class BannerModel {
  BannerModel({
    this.promotion,
    this.destination = Destination.EXTERNAL,
    this.destinationValue,
    this.imageUrl,
    this.imageAlternativeLayoutUrl,
    this.titleExtraInfo,
    this.descriptionExtraInfo,
    this.titleButton,
    this.isActive = true,
  });

  final Promotion? promotion;
  final Destination destination;
  final String? destinationValue;
  final String? imageUrl;
  final String? imageAlternativeLayoutUrl;
  final String? titleExtraInfo;
  final String? descriptionExtraInfo;
  final String? titleButton;
  final bool isActive;

  bool get extraInfoIsEmpty =>
      (titleExtraInfo ?? '').isEmpty && (descriptionExtraInfo ?? '').isEmpty;

  bool get availableExtraTitle => (titleExtraInfo ?? '').isNotEmpty;

  bool showInStoreValidate(String storeId) => isActive;

  factory BannerModel.fromEntry(
    Entry entry,
    Asset? asset, {
    Asset? assetAlternative,
    Promotion? promotion,
  }) {
    return BannerModel(promotion: promotion);
  }
}
