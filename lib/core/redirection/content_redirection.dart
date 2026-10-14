import 'dart:developer';
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/presentation/bloc/search_bar/search_bar_cubit.dart';
import 'package:app_jspecas/core/routes/app_router.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_listing.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/search_result/search_result_cubit.dart';
import 'package:contentful_api/core/enum/destination.dart';
import 'package:contentful_api/core/model/redirect_model.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:universal_html/html.dart' as html;

import 'package:go_router/go_router.dart';

abstract class ContentRedirection {
  void redirection(RedirectModel redirect);
}

class ContentRedirectionImpl implements ContentRedirection {
  late final GoRouter router;
  ContentRedirectionImpl() {
    router = getIt<GoRouter>();
  }

  @override
  void redirection(RedirectModel redirect) {
    log('Redirection:${redirect.destination} -- ${redirect.destinationValue}');
    switch (redirect.destination) {
      case Destination.EXTERNAL:
        _externalRedirection(redirect);
        break;
      case Destination.PRODUCT:
        _productRedirection(redirect);
        break;
      case Destination.SEARCH:
        _searchRedirection(redirect);
        break;
      case Destination.CATEGORY:
        _categoryRedirection(redirect);
        break;
      case Destination.BRAND:
        _brandRedirection(redirect);
        break;
      case Destination.PROMOTION:
        _promotionRedirection(redirect);
        break;
      case Destination.PROMOTION_BY_COMPANY:
        _promotionByCompanyRedirection(redirect);
        break;
      default:
    }
  }

  void _externalRedirection(RedirectModel redirect) {
    if (redirect.destinationAvailable) {
      if (kIsWeb) {
        html.window.open(redirect.destinationValue!, '_blank');
      } else {
        router.pushNamed(
          AppRoutes.genericWebView.name,
          extra: {
            'url': redirect.destinationValue,
          },
        );
      }
    }
  }

  void _productRedirection(RedirectModel redirect) {
    if (redirect.destinationAvailable) {
      router.pushRoute(
        AppRoutes.productDetails,
        pathParameters: {'id': redirect.destinationValue!},
        extra: {'id': redirect.destinationValue!},
      );
    }
  }

  void _searchRedirection(RedirectModel redirect) {
    if (redirect.destinationAvailable) {
      final cubit = getIt<SearchBarCubit>();
      final searchResultCubit = getIt<SearchResultCubit>();
      if (!cubit.validateQuery(redirect.destinationValue)) {
        return;
      }
      if (cubit.productSearchType != ProductSearchType.all) {
        cubit.setProductSearchType(ProductSearchType.all);
      }
      searchResultCubit.searchProductsV2(
        type: cubit.searchFilterType,
        query: redirect.destinationValue ?? '',
      );

      while (router.canPop()) {
        router.pop();
      }

      if (kIsWeb) {
        router.pushRoute(
          AppRoutes.productSearch,
          queryParameters: {
            'tipo_filtro': cubit.searchFilterType.value,
            'termo': redirect.destinationValue,
          },
          extra: {
            'tipo_filtro': cubit.searchFilterType.value,
            'termo': redirect.destinationValue,
          },
        );
      } else {
        router.pushNamed(
          AppRoutes.productSearch.name,
          queryParameters: {
            'query': redirect.destinationValue,
          },
        );
      }
    }
  }

  void _categoryRedirection(RedirectModel redirect) {
    if (redirect.destinationAvailable) {
      final cubit = getIt<SearchBarCubit>();

      if (kIsWeb) {
        router.pushRoute(
          AppRoutes.productSearch,
          queryParameters: {
            'tipo_filtro': cubit.searchFilterType.value,
            'tipo_busca': QueryType.category.value,
            'redirect': 'true',
            'redirectValue': redirect.destinationValue,
          },
          extra: {
            'tipo_filtro': cubit.searchFilterType.value,
            'tipo_busca': QueryType.category.value,
            'redirect': 'true',
            'redirectValue': redirect.destinationValue,
          },
        );
      } else {
        router.pushNamed(
          AppRoutes.productSearch.name,
          queryParameters: {
            'query': redirect.destinationValue,
            'queryType': QueryType.category.value,
            'redirect': 'true',
            'redirectValue': redirect.destinationValue,
          },
        );
      }
    }
  }

  void _brandRedirection(RedirectModel redirect) {
    if (redirect.destinationAvailable) {
      final cubit = getIt<SearchBarCubit>();

      if (kIsWeb) {
        router.pushRoute(
          AppRoutes.productSearch,
          queryParameters: {
            'tipo_filtro': cubit.searchFilterType.value,
            'tipo_busca': QueryType.brand.value,
            'redirect': 'true',
            'redirectValue': redirect.destinationValue,
          },
          extra: {
            'tipo_filtro': cubit.searchFilterType.value,
            'tipo_busca': QueryType.brand.value,
            'redirect': 'true',
            'redirectValue': redirect.destinationValue,
          },
        );
      } else {
        router.pushNamed(
          AppRoutes.productSearch.name,
          queryParameters: {
            'query': redirect.destinationValue,
            'queryType': QueryType.brand.value,
            'redirect': 'true',
            'redirectValue': redirect.destinationValue,
          },
        );
      }
    }
  }

  void _promotionRedirection(RedirectModel redirect) {
    if (redirect.destinationAvailable) {
      final cubit = getIt<SearchBarCubit>();

      if (kIsWeb) {
        router.pushRoute(
          AppRoutes.productSearch,
          queryParameters: {
            'tipo_filtro': cubit.searchFilterType.value,
            'tipo_busca': QueryType.promotions.value,
            'redirect': 'true',
            'redirectValue': redirect.destinationValue,
          },
          extra: {
            'tipo_filtro': cubit.searchFilterType.value,
            'tipo_busca': QueryType.promotions.value,
            'redirect': 'true',
            'redirectValue': redirect.destinationValue,
          },
        );
      } else {
        router.pushNamed(
          AppRoutes.productSearch.name,
          queryParameters: {
            'query': redirect.destinationValue,
            'queryType': QueryType.promotions.value,
            'redirect': 'true',
            'redirectValue': redirect.destinationValue,
          },
        );
      }
    }
  }

  void _promotionByCompanyRedirection(RedirectModel redirect) {
    if (redirect.destinationAvailable) {
      final cubit = getIt<SearchBarCubit>();

      if (kIsWeb) {
        router.pushRoute(
          AppRoutes.productSearch,
          queryParameters: {
            'tipo_filtro': cubit.searchFilterType.value,
            'tipo_busca': QueryType.companyPromotions.value,
            'redirect': 'true',
            'redirectValue': null,
          },
          extra: {
            'tipo_filtro': cubit.searchFilterType.value,
            'tipo_busca': QueryType.companyPromotions.value,
            'redirect': 'true',
            'redirectValue': null,
          },
        );
      } else {
        router.pushNamed(
          AppRoutes.productSearch.name,
          queryParameters: {
            'query': redirect.destinationValue,
            'queryType': QueryType.companyPromotions.value,
            'redirect': 'true',
            'redirectValue': null,
          },
        );
      }
    }
  }
}
