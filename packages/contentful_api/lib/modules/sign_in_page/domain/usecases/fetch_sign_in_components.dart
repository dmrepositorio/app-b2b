import 'package:contentful_api/core/model/mapping/mapping_entrys.dart';
import 'package:contentful_api/modules/sign_in_page/data/repositories/sign_in_content_repository_impl.dart';

class FetchSignInComponents {
  FetchSignInComponents({required this.repository});
  final SignInContentRepositoryImpl repository;

  Future<Components> fetchSignInComponents() => repository.fetchSignInComponents();
}
