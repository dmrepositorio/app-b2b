// Project imports:
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/modules/category/data/models/category_model.dart';

abstract class CategoryRemoteDataSource {
  Future<CategoryModel> getCategory(String idCategory);
}

class CategoryRemoteDataSourceImpl implements CategoryRemoteDataSource {
  final RestClient restClient;

  CategoryRemoteDataSourceImpl({required this.restClient});
  @override
  Future<CategoryModel> getCategory(String idCategory) async {
    final response = await restClient.get('/category/id/$idCategory');

    return CategoryModel.fromJson(json: response);
  }
}
