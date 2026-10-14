import 'package:contentful_api/core/model/mapping/mapping_entrys.dart';

class ContentFulHelper {
  static Map<String, Entry> getMappedEntries(List<Entry> entries) {
    return {for (final e in entries) e.sys.id: e};
  }

  static Map<String, Asset> getMappedAssets(List<Asset> assets) {
    return {for (final a in assets) a.sys.id: a};
  }

  static bool validRangeDateWithDateTime({
    required DateTime? begin,
    required DateTime? end,
  }) {
    final now = DateTime.now();
    if (begin != null && now.isBefore(begin)) return false;
    if (end != null && now.isAfter(end)) return false;
    return true;
  }
}
