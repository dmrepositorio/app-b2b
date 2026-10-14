import 'package:contentful_api/connect_api.dart';
import 'package:contentful_api/core/model/mapping/mapping_entrys.dart';

abstract class SignInContentDatasource {
  Future<Components> fetchSignInComponents();
}

class SignInContentDatasourceImpl implements SignInContentDatasource {
  SignInContentDatasourceImpl({required this.connectApi});
  final ConnectApi connectApi;

  @override
  Future<Components> fetchSignInComponents() async => Components();
}
