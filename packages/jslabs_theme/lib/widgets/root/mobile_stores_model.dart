class MobileStoresModel {
  MobileStoresModel({this.androidUrl, this.iosUrl});

  final String? androidUrl;
  final String? iosUrl;

  factory MobileStoresModel.fromJson(Map<String, dynamic> json) {
    return MobileStoresModel(
      androidUrl: json['android'] as String?,
      iosUrl: json['ios'] as String?,
    );
  }
}

typedef MobileStores = MobileStoresModel;
