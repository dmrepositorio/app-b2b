import 'package:contentful_api/core/model/mapping/mapping_entrys.dart';

class SignInContentModel {
  SignInContentModel({
    this.isActive = false,
    this.urlImageWeb,
    this.urlImageMobile,
  });

  final bool isActive;
  final String? urlImageWeb;
  final String? urlImageMobile;

  factory SignInContentModel.fromEntry(
    EntryFields fields,
    Asset? assetWeb,
    Asset? assetMobile,
  ) {
    return SignInContentModel(
      isActive: fields.isActive,
      urlImageWeb: assetWeb?.fields?.file?.url,
      urlImageMobile: assetMobile?.fields?.file?.url,
    );
  }
}
