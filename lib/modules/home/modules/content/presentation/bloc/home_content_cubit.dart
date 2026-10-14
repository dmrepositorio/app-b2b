import 'dart:developer';

import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/redirection/content_redirection.dart';
import 'package:app_jspecas/modules/company/domain/entities/company.dart';
import 'package:app_jspecas/modules/company/domain/usecases/retrieve_company.dart';
import 'package:app_jspecas/modules/home/modules/content/domain/usecases/get_home_content_components.dart';
import 'package:app_jspecas/modules/home/modules/content/presentation/bloc/home_content_state.dart';
import 'package:app_jspecas/modules/home/modules/content/presentation/widgets/category/category_home_widget.dart';
import 'package:app_jspecas/modules/home/modules/content/presentation/widgets/category/layout_web/category_home_widget_web.dart';
import 'package:app_jspecas/modules/home/modules/content/presentation/widgets/main_banners/home_carousel_widget.dart';
import 'package:app_jspecas/modules/home/modules/content/presentation/widgets/main_banners/layout_web/home_carousel_widget_web.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/products_carousel/products_carousel_cubit.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/carousel_products/generic_carousel_products.dart';
import 'package:contentful_api/core/enum/banner_size.dart';
import 'package:contentful_api/core/enum/destination.dart';
import 'package:contentful_api/core/enum/types_entry_contentful.dart';
import 'package:contentful_api/core/helper/contentful_helper.dart';
import 'package:contentful_api/core/model/mapping/mapping_entrys.dart';
import 'package:contentful_api/core/model/redirect_model.dart';
import 'package:contentful_api/modules/content/data/models/banner_model.dart';
import 'package:contentful_api/modules/content/data/models/carousel_product_model.dart';
import 'package:contentful_api/modules/content/data/models/category_item_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeContentCubit extends Cubit<HomeContentState> {
  late final GetHomeContentComponents _getHomeContentComponents;

  final List<Widget> _homeComponents = [];
  final List<Widget> _homeComponentsWeb = [];
  late Map<String, Entry> entries = {};
  late Map<String, Asset> assets = {};
  late final RetrieveCompany _retrieveCompany;

  HomeContentCubit({
    required GetHomeContentComponents getHomeContentComponents,
    required RetrieveCompany retrieveCompany,
  }) : super(
          HomeContentInitial(),
        ) {
    _getHomeContentComponents = getHomeContentComponents;
    _retrieveCompany = retrieveCompany;
    _getComponents();
  }

  bool _seeMoreCategory = false;
  int _listCategoryLength = 8;
  int _listCategoryFromContentful = 0;

  bool get seeMoreCategory => _seeMoreCategory;
  int get listCategoryLength => _listCategoryLength;
  int get listCategoryFromContentFul => _listCategoryFromContentful;
  List<Widget> get homeComponents => _homeComponents;
  List<Widget> get homeComponentsWeb => _homeComponentsWeb;

  Company? get companyCache =>
      _retrieveCompany(NoParams()).getOrElse(() => null);

  void refreshHome() {
    _homeComponents.clear();
    _homeComponentsWeb.clear();
    _getComponents();
  }

  Future<void> _getComponents() async {
    emit(HomeContentLoading(homeContentComponents: const []));

    try {
      final componentsHomeContentful = await _getHomeContentComponents(
        GetTypeHomeParams(
          coreTypeEntry: _defineTypeHomeComponent(),
        ),
      );

      componentsHomeContentful.fold(
        (failure) {
          emit(
            HomeContentError(
                title: 'Ocorreu um erro',
                message: 'Erro ao carregar componentes da Home!'),
          );
        },
        (success) {
          entries = ContentFulHelper.getMappedEntries(success.includes.entry);
          assets = ContentFulHelper.getMappedAssets(success.includes.asset);

          _handleComponentesToHome(homeComponenets: success);
        },
      );

      if (kIsWeb) {
        if (_homeComponentsWeb.isEmpty) {
          emit(HomeContentEmpty());
        } else {
          emit(HomeContentLoaded(homeContentComponents: _homeComponentsWeb));
        }
      } else if (_homeComponents.isEmpty) {
        emit(HomeContentEmpty());
      } else {
        emit(HomeContentLoaded(homeContentComponents: _homeComponents));
      }
    } catch (e) {
      log('Error in _getComponents - Stack: $e');
      emit(
        HomeContentError(
          title: 'Ocorreu um erro',
          message: 'Erro ao carregar componentes da Home!',
        ),
      );
    }
  }

  void _handleComponentesToHome({
    required Components homeComponenets,
  }) {
    if (homeComponenets.items.isEmpty) {
      emit(
        HomeContentError(
          title: 'Ocorreu um erro',
          message: 'Erro ao carregar componentes da Home!',
        ),
      );
      return;
    }

    final entryComponents = homeComponenets.items.first.fields.components
        .where(
          (item) => entries[item.sys.id] != null,
        )
        .map((item) => entries[item.sys.id]!);

    try {
      for (final entry in entryComponents) {
        if (entry.sys.contentType?.sys.id ==
            TypesEntryContentFul.category.name) {
          _buildCategorySession(entry, homeComponenets);
        }

        if (entry.sys.contentType?.sys.id ==
            TypesEntryContentFul.carouselBanners.name) {
          _buildCarouselBanners(entry, homeComponenets);
        }

        if (entry.sys.contentType?.sys.id ==
            TypesEntryContentFul.carouselProducts.name) {
          _buildCarouselProducts(entry, homeComponenets);
        }
      }
    } catch (e) {
      log('Error in _handleComponentesToHome - Stack: $e');
      rethrow;
    }
  }

  void _buildCategorySession(Entry entry, Components components) {
    try {
      if (_isActiveComponent(entry)) {
        List<CategoryItemModel> itemsCategory = [];

        for (final item in entry.fields.components) {
          final entryCardCategory = entries[item.sys.id];
          final assetsCardCategory =
              assets[entryCardCategory?.fields.categoryImage?.sys.id];

          if (entryCardCategory != null) {
            final categoryItem = CategoryItemModel.fromEntry(
                entryCardCategory, assetsCardCategory);

            if (categoryItem.isActive) {
              itemsCategory.add(categoryItem);
            }
          }
        }

        if (itemsCategory.isNotEmpty) {
          _listCategoryFromContentful = itemsCategory.length;

          _homeComponentsWeb.add(
            CategoryHomeWidgetWeb(
              title: entry.fields.title,
              itemsCategory: itemsCategory,
            ),
          );

          _homeComponents.add(
            CategoryHomeWidget(
              title: entry.fields.title,
              itemsCategory: itemsCategory,
              display: entry.fields.displayCategory,
            ),
          );
        }
      }
    } catch (e) {
      log('Error in _buildCategorySession - Stack: $e');
      rethrow;
    }
  }

  void _buildCarouselBanners(Entry entry, Components components) {
    try {
      if (_isActiveComponent(entry)) {
        final List<BannerModel> listBanners = [];
        for (final item in entry.fields.components) {
          final entryBanner = entries[item.sys.id];
          final assetBanner = assets[entryBanner?.fields.image?.sys.id];
          final assetBannerAlternative =
              assets[entryBanner?.fields.imageAlternative?.sys.id];

          if (entryBanner != null) {
            List<Promotion> promotionshandle = [];
            for (final Environment promo in entryBanner.fields.promotions) {
              final entryPromo = entries[promo.sys.id];
              if (entryPromo != null) {
                promotionshandle.add(Promotion.fromEntry(entryPromo));
              }
            }

            bool isAvailableFromPromotion = true;
            Promotion? promotionAvailable;

            final Company? cachedCompany = companyCache;

            if (promotionshandle.isNotEmpty) {
              for (final promo in promotionshandle) {
                isAvailableFromPromotion =
                    num.parse(promo.companyId) == cachedCompany?.id ||
                        promo.companyId == '0';

                if (isAvailableFromPromotion) {
                  promotionAvailable = promo;
                  break;
                }
              }
            }

            final banner = BannerModel.fromEntry(
              entryBanner,
              assetBanner,
              assetAlternative: assetBannerAlternative,
              promotion: promotionAvailable,
            );

            if (banner.isActive &&
                isAvailableFromPromotion &&
                banner
                    .showInStoreValidate(cachedCompany?.id.toString() ?? '')) {
              listBanners.add(banner);
            }
          }
        }

        final bannerSize = BannerSize.values.firstWhere(
          (s) => s.name == entry.fields.size?.name,
        );

        final bannerSizeWeb = BannerSizeWeb.values.firstWhere(
          (s) => s.name == entry.fields.size?.name,
        );
        if (listBanners.isNotEmpty) {
          _homeComponentsWeb.add(
            HomeCarouselWidgetWeb(
              title: entry.fields.title,
              sizeCarousel: entry.fields.size,
              autoPlay: entry.fields.autoPlayCarousel ?? false,
              listBanners: listBanners,
              bannerSize: bannerSizeWeb,
            ),
          );

          _homeComponents.add(
            HomeCarouselWidget(
              title: entry.fields.title,
              sizeCarousel: entry.fields.size,
              listBanners: listBanners,
              bannerSize: bannerSize,
              autoPlay: entry.fields.autoPlayCarousel ?? false,
            ),
          );
        }
      }
    } catch (e) {
      log('Error in _buildCarouselBanners - Stack: $e');
      rethrow;
    }
  }

  void _buildCarouselProducts(Entry entry, Components components) {
    try {
      if (_isActiveComponent(entry)) {
        CarouselProductModel? carouselProducts;

        List<Promotion> promotionshandle = [];
        for (final Environment promo in entry.fields.promotions) {
          final entryPromo = entries[promo.sys.id];
          if (entryPromo != null) {
            promotionshandle.add(Promotion.fromEntry(entryPromo));
          }
        }

        bool isAvailableFromPromotion = true;
        Promotion? promotionAvailable;

        final Company? cachedCompany = companyCache;

        if (promotionshandle.isNotEmpty) {
          for (final promo in promotionshandle) {
            isAvailableFromPromotion =
                num.parse(promo.companyId) == cachedCompany?.id ||
                    promo.companyId == '0';

            if (isAvailableFromPromotion) {
              promotionAvailable = promo;
              break;
            }
          }
        }

        if (promotionAvailable != null) {
          final carouselProduct =
              CarouselProductModel.fromEntry(entry, promotionAvailable);
          carouselProducts = carouselProduct;
        }

        if (carouselProducts != null) {
          _homeComponentsWeb.add(
            BlocProvider(
              create: (context) => ProductsCarouselCubit(
                typeCarouselProducts: TypeCarouselProducts.products,
                promotion: carouselProducts?.promotion,
              ),
              child: GenericCarouselProductsWidget(
                title: entry.fields.title,
                subtitle: entry.fields.subtitle,
                seeMoreAction: () {
                  _redirectOnTapCarouselProductSeeMore(
                    promotion: promotionAvailable!,
                  );
                },
                shimmerCount: 7,
              ),
            ),
          );

          _homeComponents.add(
            BlocProvider(
              create: (context) => ProductsCarouselCubit(
                typeCarouselProducts: TypeCarouselProducts.products,
                promotion: carouselProducts?.promotion,
              ),
              child: GenericCarouselProductsWidget(
                title: entry.fields.title,
                subtitle: entry.fields.subtitle,
                seeMoreAction: () {
                  _redirectOnTapCarouselProductSeeMore(
                    promotion: promotionAvailable!,
                  );
                },
                shimmerCount: 7,
              ),
            ),
          );
        }
      }
    } catch (e) {
      log('Error in _buildCarouselProducts - Stack: $e');
      rethrow;
    }
  }

  void toggleSeeMoreCategories() {
    _seeMoreCategory = !seeMoreCategory;
    _listCategoryLength = _seeMoreCategory ? _listCategoryFromContentful : 8;
    emit(
      HomeCategorySeeMore(
        seeMore: _seeMoreCategory,
        listLength: _listCategoryLength,
      ),
    );

    emit(HomeContentLoaded(homeContentComponents: _homeComponents));
  }

  int onPageChangedCarousel(int index) {
    emit(CarouselIndexPosition(indexCarousel: index));
    emit(HomeContentLoaded(homeContentComponents: _homeComponents));

    return index;
  }

  bool _isActiveComponent(Entry entry) {
    final bool isValidOnDate = ContentFulHelper.validRangeDateWithDateTime(
      begin: entry.fields.beginDate,
      end: entry.fields.endDate,
    );
    return entry.fields.isActive && isValidOnDate;
  }

  CoreTypeEntry _defineTypeHomeComponent() {
    final isB2b = getIt<MenuCubit>().user?.profile?.isB2B ?? true;

    final typeHome = kIsWeb
        ? (isB2b ? CoreTypeEntry.homeWebB2b : CoreTypeEntry.homeWeb)
        : (isB2b ? CoreTypeEntry.homeMobileB2b : CoreTypeEntry.homeMobile);

    return typeHome;
  }

  void _redirectOnTapCarouselProductSeeMore({required Promotion promotion}) {
    final redirect = ContentRedirectionImpl();
    if (promotion.filterByCompany) {
      RetrieveCompany retrieveCompany = getIt<RetrieveCompany>();

      Company? company = retrieveCompany(NoParams()).getOrElse(() => null);

      redirect.redirection(
        RedirectModel(
          destination: Destination.PROMOTION_BY_COMPANY,
          destinationValue: company?.id.toString(),
        ),
      );
    } else {
      String destination = '';

      for (final id in promotion.filterByIds ?? []) {
        destination += '$id/';
      }

      destination = destination.substring(0, destination.length - 1);

      redirect.redirection(
        RedirectModel(
          destination: Destination.PROMOTION,
          destinationValue: destination,
        ),
      );
    }
  }
}
