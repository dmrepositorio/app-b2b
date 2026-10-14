// Dart imports:

// Project imports:
import 'package:app_jspecas/core/data/datasources/local_client.dart';

abstract class CategoryLocalDataSource {}

class CategoryLocalDataSourceImpl implements CategoryLocalDataSource {
  final LocalClient localClient;

  CategoryLocalDataSourceImpl({required this.localClient});
}
