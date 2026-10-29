// Dart imports:

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/config/environment_config.dart';
import 'package:app_jspecas/core/data/datasources/rest_client.dart';
import 'package:app_jspecas/modules/auth/data/models/auth_result_model.dart';
import 'package:app_jspecas/modules/auth/data/models/password_reset_result_model.dart';
import 'package:app_jspecas/modules/auth/data/models/user_exists_status_model.dart';
import 'package:contentful_api/connect_api.dart';
import 'package:contentful_api/core/model/mapping/mapping_entrys.dart';
import 'package:contentful_api/modules/sign_in_page/data/datasource/sign_in_content_datasource.dart';
import 'package:contentful_api/modules/sign_in_page/data/repositories/sign_in_content_repository_impl.dart';
import 'package:contentful_api/modules/sign_in_page/domain/usecases/fetch_sign_in_components.dart';

abstract class RemoteAuthDatasource {
  Future<AuthResultModel> signIn({
    required String username,
    required String cgccpf,
    required String password,
    required String type,
    String? token,
  });

  Future<UserExistsStatusModel> userExists({
    required String cgccpf,
  });

  Future<String> createExternalUser({
    required String cgccpf,
    required String password,
    String? token,
  });

  Future<String> regenerateVerificationCode({
    required String cgccpf,
    String? token,
  });

  Future<String> verifyEmail({
    required String cgccpf,
    required String verificationCode,
    String? token,
  });

  Future<PasswordResetResultModel> requestPasswordReset({
    required String cgccpf,
    String? token,
  });

  Future<String> resetPassword({
    required String userId,
    required String password,
    required String verificationCode,
    String? token,
  });

  Future<Components> fetchSignInComponents();

  /// Encerra a sessão no servidor: o token deixa de valer na hora.
  Future<void> signOut();
}

class RemoteAuthDatasourceImpl implements RemoteAuthDatasource {
  final RestClient restClient;
  final EnvironmentConfig environmentConfig;
  late final ConnectApi _connectApi;
  late final FetchSignInComponents _repositoryContentFul;

  RemoteAuthDatasourceImpl({
    required this.restClient,
    required this.environmentConfig,
  }) {
    final ContentConnectKeys keys =
        getIt<EnvironmentConfig>().getContentConnectKeys;

    _connectApi = ConnectApi(
      accessToken: keys.accessToken,
      environment: keys.environment,
      spaceId: keys.spaceId,
    );

    _repositoryContentFul = FetchSignInComponents(
        repository: SignInContentRepositoryImpl(
      source: SignInContentDatasourceImpl(connectApi: _connectApi),
    ));
  }

  @override
  Future<AuthResultModel> signIn({
    required String username,
    required String cgccpf,
    required String password,
    required String type,
    String? token,
  }) async {
    final payload = {
      'username': username,
      'cgc_cpf': cgccpf,
      'password': password,
      'token': token,
    };

    final response = await restClient.post(
      '/gateway/login?type=$type',
      body: payload,
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    return AuthResultModel.fromJson(
      json: response,
    );
  }

  @override
  Future<UserExistsStatusModel> userExists({required String cgccpf}) async {
    final userExist = await restClient.get(
      '/user/exists/$cgccpf',
    );

    return UserExistsStatusModel.fromJson(
      json: userExist,
    );
  }

  @override
  Future<String> createExternalUser({
    required String cgccpf,
    required String password,
    String? token,
  }) async {
    final payload = {
      'cgc_cpf': cgccpf,
      'password': password,
    };

    final response = await restClient.post(
      '/user',
      body: payload,
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    return response['detalhes'];
  }

  @override
  Future<String> regenerateVerificationCode({
    required String cgccpf,
    String? token,
  }) async {
    final response = await restClient.put(
      '/user/regenerate/$cgccpf',
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    return response['detalhes'];
  }

  @override
  Future<String> verifyEmail({
    required String cgccpf,
    required String verificationCode,
    String? token,
  }) async {
    final payload = {
      'cgc_cpf': cgccpf,
      'code': verificationCode,
    };

    final response = await restClient.put(
      '/user/verify',
      body: payload,
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    return response['detalhes'];
  }

  @override
  Future<PasswordResetResultModel> requestPasswordReset({
    required String cgccpf,
    String? token,
  }) async {
    final response = await restClient.post(
      '/user/password/redefine/$cgccpf',
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    return PasswordResetResultModel.fromJson(
      json: response,
    );
  }

  @override
  Future<String> resetPassword({
    required String userId,
    required String password,
    required String verificationCode,
    String? token,
  }) async {
    final payload = {
      'password': password,
      'code': verificationCode,
    };

    final response = await restClient.put(
      '/user/password/change/$userId',
      body: payload,
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    return response['detalhes'];
  }

  // String _base64Encode(Map<String, dynamic> payload) {
  //   final payloadString = jsonEncode(payload);
  //   final bytes = utf8.encode(payloadString);
  //   final base64String = base64.encode(bytes);
  //   return base64String;
  // }

  @override
  Future<Components> fetchSignInComponents() async {
    final responde = await _repositoryContentFul.fetchSignInComponents();

    return responde;
  }

  @override
  Future<void> signOut() async {
    await restClient.post('/gateway/logout');
  }
}
