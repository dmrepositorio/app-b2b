// Dart imports:
import 'dart:convert';

// Project imports:
import 'package:app_jspecas/core/data/datasources/local_client.dart';
import 'package:app_jspecas/modules/auth/data/models/token_model.dart';
import 'package:app_jspecas/modules/auth/data/models/user_model.dart';

abstract class LocalAuthDatasource {
  Future<bool> cacheUser({required UserModel user});
  Future<bool> deleteUser();
  UserModel? getUser();

  TokenModel? retrieveAccessToken();
  Future<bool> saveAccessToken({required TokenModel token});
  Future<bool> deleteAccessToken();
}

class LocalAuthDatasourceImpl implements LocalAuthDatasource {
  final LocalClient localClient;

  LocalAuthDatasourceImpl({required this.localClient});

  final String userKey = 'CACHED_USER';
  final String tokenKey = 'CACHED_TOKEN';

  @override
  UserModel? getUser() {
    final json = localClient.getValue<String>(key: userKey);

    if (json == null) {
      return null;
    }
    return UserModel.fromJson(
      json: jsonDecode(json),
    );
  }

  @override
  Future<bool> cacheUser({required UserModel user}) async {
    final json = jsonEncode(user.toJson());

    return await localClient.setValue<String>(
      key: userKey,
      value: json,
    );
  }

  @override
  Future<bool> deleteUser() async {
    return await localClient.deleteValue(key: userKey);
  }

  @override
  TokenModel? retrieveAccessToken() {
    final json = localClient.getValue<String>(key: tokenKey);

    if (json == null) {
      return null;
    }
    return TokenModel.fromJson(json: jsonDecode(json));
  }

  @override
  Future<bool> saveAccessToken({required TokenModel token}) async {
    final json = jsonEncode(token.toJson());

    final bool result = await localClient.setValue<String>(
      key: tokenKey,
      value: json,
    );

    return result;
  }

  @override
  Future<bool> deleteAccessToken() async {
    return await localClient.deleteValue(key: tokenKey);
  }
}
