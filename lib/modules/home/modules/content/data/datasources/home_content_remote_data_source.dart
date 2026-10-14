import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/config/environment_config.dart';

import 'package:contentful_api/connect_api.dart';
import 'package:contentful_api/core/enum/types_entry_contentful.dart';
import 'package:contentful_api/core/model/mapping/mapping_entrys.dart';
import 'package:contentful_api/modules/content/data/repositories/content_repository_impl.dart';
import 'package:contentful_api/modules/content/domain/usecases/fetch_home_components.dart';
import 'package:contentful_api/modules/content/data/datasource/content_data_source.dart';

abstract class HomeContentRemoteDataSource {
  Future<Components> getHomeContentComponents({
    required CoreTypeEntry coreTypeEntry,
  });
}

class HomeContentRemoteDataSourceImpl implements HomeContentRemoteDataSource {
  late final ConnectApi _connectApi;
  late final FetchHomeContentComponents _repositoryContentFul;

  HomeContentRemoteDataSourceImpl() {
    final ContentConnectKeys keys =
        getIt<EnvironmentConfig>().getContentConnectKeys;

    _connectApi = ConnectApi(
      accessToken: keys.accessToken,
      environment: keys.environment,
      spaceId: keys.spaceId,
    );

    _repositoryContentFul = FetchHomeContentComponents(
      repository: ContentRepositoryImpl(
        source: ContentDataSourceImpl(connectApi: _connectApi),
      ),
    );
  }

  @override
  Future<Components> getHomeContentComponents({
    required CoreTypeEntry coreTypeEntry,
  }) async {
    final responde = await _repositoryContentFul.fetchHomeContentComponents(
      coreTypeEntry: coreTypeEntry,
    );

    return responde;
  }
}
