import 'package:dio/dio.dart';

// TODO: interceptor desativado
class RefreshTokenInterceptor extends Interceptor {
  // final _refreshTokenLock = Lock();
  // final List<void Function()> _pendingRequests = [];
  // bool _isRefreshing = false;

  // @override
  // Future<void> onResponse(
  //   Response<dynamic> response,
  //   ResponseInterceptorHandler handler,
  // ) async {
  //   Response? newResponse;

  //   if (response.statusCode == 401) {
  //     final dio = getIt<Dio>();
  //     final previousRequest = response.requestOptions;
  //     final remoteAuthDatasource = getIt<RemoteAuthDatasource>();
  //     final localAuthDatasource = getIt<LocalAuthDatasource>();

  //     if ((localAuthDatasource.retrieveAccessToken() == null ||
  //             localAuthDatasource.retrieveAccessToken()!.accessToken.isEmpty) &&
  //         (Helpers.getCurrentUrlPath(null) != '/registrar') &&
  //         Helpers.getCurrentUrlPath(null) != '/signUp') {
  //       getIt<GoRouter>().goNamed(AppRoutes.signIn.name);
  //       return handler.next(response);
  //     }

  //     if (_isRefreshing) {
  //       _pendingRequests.add(() async {
  //         final newResponse = await dio.request(
  //           previousRequest.path,
  //           queryParameters: previousRequest.queryParameters,
  //           data: previousRequest.data,
  //           options: Options(
  //             method: previousRequest.method,
  //             headers: {
  //               'Authorization':
  //                   'Bearer ${localAuthDatasource.retrieveAccessToken()!.accessToken}',
  //             },
  //           ),
  //         );
  //         handler.resolve(newResponse);
  //       });
  //       return;
  //     }

  //     _isRefreshing = true;

  //     await _refreshTokenLock.synchronized(() async {
  //       late final TokenModel refreshTokenResult;

  //       try {
  //         refreshTokenResult = await remoteAuthDatasource.refreshToken();
  //         await localAuthDatasource.saveAccessToken(token: refreshTokenResult);
  //       } catch (e) {
  //         log('Error refreshing token: $e');
  //         getIt<GoRouter>().goNamed(AppRoutes.signIn.name);
  //         _isRefreshing = false;
  //         _pendingRequests.clear();
  //         return handler.next(response);
  //       }

  //       if (refreshTokenResult.accessToken.isEmpty) {
  //         getIt<GoRouter>().goNamed(AppRoutes.signIn.name);
  //         _isRefreshing = false;
  //         _pendingRequests.clear();
  //       } else {
  //         log('Token updated, retrying requests');
  //         newResponse = await dio.request(
  //           previousRequest.path,
  //           queryParameters: previousRequest.queryParameters,
  //           data: previousRequest.data,
  //           options: Options(
  //             method: previousRequest.method,
  //             headers: {
  //               'Authorization': 'Bearer ${refreshTokenResult.accessToken}',
  //             },
  //           ),
  //         );

  //         for (var pendingRequest in _pendingRequests) {
  //           pendingRequest();
  //         }
  //         _pendingRequests.clear();
  //         _isRefreshing = false;
  //       }
  //     });
  //   }

  //   if (newResponse != null) {
  //     return handler.resolve(newResponse!);
  //   }

  //   return handler.next(response);
  // }
}
