import 'package:contentful_api/core/model/mapping/mapping_entrys.dart';
import 'package:contentful_api/modules/sign_in_page/data/datasource/sign_in_content_datasource.dart';

class SignInContentRepositoryImpl {
  SignInContentRepositoryImpl({required this.source});
  final SignInContentDatasource source;

  Future<Components> fetchSignInComponents() => source.fetchSignInComponents();
}
