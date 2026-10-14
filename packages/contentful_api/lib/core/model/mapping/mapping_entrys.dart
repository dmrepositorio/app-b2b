export 'package:contentful_api/modules/content/data/models/banner_model.dart' show Promotion;

class Components {
  Components({this.items = const [], Includes? includes})
      : includes = includes ?? Includes();

  final List<Entry> items;
  final Includes includes;
}

class Includes {
  Includes({this.entry = const [], this.asset = const []});
  final List<Entry> entry;
  final List<Asset> asset;
}

class Entry {
  Entry({required this.sys, required this.fields});
  final Sys sys;
  final dynamic fields;
}

class Sys {
  Sys({required this.id});
  final String id;
}

class Asset {
  Asset({required this.sys, this.fields});
  final Sys sys;
  final AssetFields? fields;
}

class AssetFields {
  AssetFields({this.file});
  final AssetFile? file;
}

class AssetFile {
  AssetFile({this.url});
  final String? url;
}

class EntryFields {
  EntryFields({
    this.entry,
    this.components = const [],
    this.title,
    this.displayCategory,
    this.size,
    this.autoPlayCarousel,
    this.promotions = const [],
    this.subtitle,
    this.beginDate,
    this.endDate,
    this.isActive = false,
    this.imageSignInWeb,
    this.imageSignInMobile,
  });

  final EntryFields? entry;
  final List<dynamic> components;
  final String? title;
  final dynamic displayCategory;
  final dynamic size;
  final bool? autoPlayCarousel;
  final List<Environment> promotions;
  final String? subtitle;
  final DateTime? beginDate;
  final DateTime? endDate;
  final bool isActive;
  final Environment? imageSignInWeb;
  final Environment? imageSignInMobile;
}

class Environment {
  Environment({required this.sys});
  final Sys sys;
}
