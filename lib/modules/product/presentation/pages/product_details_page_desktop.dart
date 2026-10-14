// Flutter imports:
import 'dart:async';

import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/products_carousel/products_carousel_cubit.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/carousel_products/generic_carousel_products.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_application/application_table.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_card/chip_promotion.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_details_last_price.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_price_info.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

// Project imports:
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/product_details/product_details_cubit.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/product_details/product_details_states.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_details/desktop/product_details_desktop_dimensions_card.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_details/desktop/product_details_desktop_image_preview.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_details/desktop/product_details_desktop_info_card.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_details/desktop/product_details_desktop_partnumber_history_table.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_details/desktop/product_details_desktop_stock_availabilty_shimmer.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_details/desktop/product_details_desktop_stock_availabilty_table.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_details/desktop/product_details_desktop_traits_table.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';

enum ProductDetailsPageDesktopSections {
  similarProducts,
  applicationsVehicles,
  stockAvailability,
  traits,
  partNumberHistory,
}

class ProductDetailsPageDesktop extends StatefulWidget {
  const ProductDetailsPageDesktop({super.key});

  @override
  State<ProductDetailsPageDesktop> createState() =>
      _ProductDetailsPageDesktopState();
}

class _ProductDetailsPageDesktopState extends State<ProductDetailsPageDesktop>
    with TickerProviderStateMixin {
  final GlobalKey _buttonKey = GlobalKey();

  final GlobalKey _productStorageAvailabilityKey = GlobalKey();
  final GlobalKey _productTraitsKey = GlobalKey();
  final GlobalKey _productPartNumberHistoryKey = GlobalKey();
  final GlobalKey _similarProductsKey = GlobalKey();
  final GlobalKey _applicationsVehicles = GlobalKey();

  TabController? _tabController;
  double positionControll = 0;
  bool _tabBarControllerUpdated = false;

  bool _isVisible = false;
  Timer? _timer;
  late final ScrollController _scrollController;

  @override
  void initState() {
    _scrollController = ScrollController();

    _tabController = TabController(
      length: ProductDetailsPageDesktopSections.values.length,
      vsync: this,
    );

    super.initState();
  }

  void _updateTabBarController() {
    setState(() {
      _tabController?.dispose();
      _tabController =
          TabController(length: sectionsFiltered.length, vsync: this);
      _tabBarControllerUpdated = true;
    });
  }

  List<ProductDetailsPageDesktopSections> get sectionsFiltered {
    return Helpers.sectionsPdpFiltered([
      context.read<ProductDetailsCubit>().haveSimilarProducts
          ? null
          : ProductDetailsPageDesktopSections.similarProducts,
      context.read<ProductDetailsCubit>().haveApplicationsVehicle
          ? null
          : ProductDetailsPageDesktopSections.applicationsVehicles,
    ]);
  }

  double get alignmentScrollable {
    switch (MaterialTheme.getScreenSize(context)) {
      case ScreenSize.large:
        return 0.28;
      case ScreenSize.extraLarge:
        return 0.2;

      case ScreenSize.expanded:
        return 0.32;
      default:
        return 0.2;
    }
  }

  void _navigateToSection(ProductDetailsPageDesktopSections section) {
    final cubit = context.read<ProductDetailsCubit>();

    if (cubit.haveSimilarProducts &&
        section == ProductDetailsPageDesktopSections.similarProducts) {
      Scrollable.ensureVisible(
        _similarProductsKey.currentContext!,
        alignment: alignmentScrollable +
            (MaterialTheme.getScreenSize(context) == ScreenSize.large
                ? 0.6
                : 0.2),
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    } else if (cubit.haveApplicationsVehicle &&
        section == ProductDetailsPageDesktopSections.applicationsVehicles) {
      Scrollable.ensureVisible(
        _applicationsVehicles.currentContext!,
        alignment: alignmentScrollable +
            (MaterialTheme.getScreenSize(context) == ScreenSize.large
                ? 0.5
                : 0.2),
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    } else if (cubit.productStorageAvailability != null &&
        section == ProductDetailsPageDesktopSections.stockAvailability) {
      Scrollable.ensureVisible(
        _productStorageAvailabilityKey.currentContext!,
        alignment: alignmentScrollable +
            (MaterialTheme.getScreenSize(context) == ScreenSize.large
                ? 0.0
                : 0.2),
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    } else if ((cubit.product?.hasTraits ?? false) &&
        section == ProductDetailsPageDesktopSections.traits) {
      Scrollable.ensureVisible(
        _productTraitsKey.currentContext!,
        alignment: alignmentScrollable -
            (MaterialTheme.getScreenSize(context) == ScreenSize.large
                ? 0.5
                : 0.2),
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    } else if (cubit.partNumberHistory.isNotEmpty &&
        section == ProductDetailsPageDesktopSections.partNumberHistory) {
      Scrollable.ensureVisible(
        _productPartNumberHistoryKey.currentContext!,
        alignment: alignmentScrollable -
            (MaterialTheme.getScreenSize(context) == ScreenSize.large
                ? 0.5
                : 0.2),
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void didChangeDependencies() {
    _scrollController.addListener(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        RenderBox? renderBox =
            _buttonKey.currentContext?.findRenderObject() as RenderBox?;

        if (_timer != null) {
          _timer!.cancel();
        }

        _timer = Timer(const Duration(milliseconds: 500), () {
          if (renderBox != null) {
            final double yPosition = renderBox.localToGlobal(Offset.zero).dy;

            if (yPosition < 0) {
              if (!_isVisible) {
                setState(() {
                  _isVisible = true;
                });
              }
            } else {
              if (_isVisible) {
                setState(() {
                  _isVisible = false;
                });
              }
            }
          }
        });
      });
    });

    _scrollController.addListener(
      () {
        for (var section in sectionsFiltered) {
          final renderBox = _getRenderBoxForSection(section);

          if (renderBox != null) {
            double yPosition = renderBox.localToGlobal(Offset.zero).dy - 250;
            final double positionWithHeight =
                ((_scrollController.position.pixels + renderBox.size.height) -
                    yPosition.abs());

            if (_tabController?.index == sectionsFiltered.last.index) {
              yPosition - 650;
            }

            if (_scrollController.position.pixels > yPosition &&
                _scrollController.position.pixels < positionWithHeight) {
              int currentIndex = _tabController?.index ?? -1;
              int newIndex = sectionsFiltered.indexOf(section);

              if (currentIndex != newIndex) {
                _tabController?.animateTo(newIndex);
              }
              break;
            }
          }
        }
      },
    );

    super.didChangeDependencies();
  }

  RenderBox? _getRenderBoxForSection(
      ProductDetailsPageDesktopSections section) {
    switch (section) {
      case ProductDetailsPageDesktopSections.similarProducts:
        return _similarProductsKey.currentContext?.findRenderObject()
            as RenderBox?;
      case ProductDetailsPageDesktopSections.applicationsVehicles:
        return _applicationsVehicles.currentContext?.findRenderObject()
            as RenderBox?;
      case ProductDetailsPageDesktopSections.stockAvailability:
        return _productStorageAvailabilityKey.currentContext?.findRenderObject()
            as RenderBox?;
      case ProductDetailsPageDesktopSections.traits:
        return _productTraitsKey.currentContext?.findRenderObject()
            as RenderBox?;
      case ProductDetailsPageDesktopSections.partNumberHistory:
        return _productPartNumberHistoryKey.currentContext?.findRenderObject()
            as RenderBox?;

      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductDetailsCubit>();
    return Scaffold(
      backgroundColor: SoColor.background,
      body: BlocBuilder<ProductDetailsCubit, ProductDetailsState>(
        builder: (context, state) {
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            if (state is ProductDetailsChanged && !_tabBarControllerUpdated) {
              _updateTabBarController();
            }
          });

          return Stack(
            children: [
              SingleChildScrollView(
                controller: _scrollController,
                child: Center(
                  child: ConstrainedBox(
                    constraints: MaterialTheme.getScreenSize(context) !=
                            ScreenSize.compact
                        ? const BoxConstraints(
                            maxWidth: 1400,
                          )
                        : const BoxConstraints(),
                    child: Column(
                      children: [
                        Column(
                          children: [
                            const Gap(22),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 22.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: ProductDetailsDesktopImagePreview(
                                      product: cubit.product!,
                                    ),
                                  ),
                                  const Gap(22),
                                  Expanded(
                                    child: Column(
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          children: [
                                            cubit.product?.promotion != null &&
                                                    cubit.product!.promotion!
                                                        .isEmptyPromotion
                                                ? const ChipPromotion()
                                                : const SizedBox.shrink()
                                          ],
                                        ),
                                        ProductDetailsDesktopInfoCard(
                                          product: cubit.product!,
                                          stockCompany: cubit.cachedCompany!,
                                          buttonKey: _buttonKey,
                                        ),
                                        if (cubit.productLastPrice != null &&
                                            cubit.productLastPrice!
                                                .isValidLastPrice &&
                                            getIt<OrderWalletCubit>()
                                                .hasValidActiveOrder &&
                                            !(getIt<MenuCubit>()
                                                    .user
                                                    ?.profile
                                                    ?.isB2B ??
                                                true))
                                          Column(
                                            children: [
                                              const Gap(22),
                                              ProductDetailsLastPrice(
                                                clientName:
                                                    getIt<OrderWalletCubit>()
                                                        .activeOrder
                                                        ?.corporativeName,
                                                orderId: cubit
                                                    .productLastPrice?.id
                                                    .toString(),
                                                productName:
                                                    cubit.product?.name,
                                                quantity: cubit
                                                    .productLastPrice?.quantity
                                                    .toString(),
                                                unitPrice: cubit
                                                    .productLastPrice
                                                    ?.unityPriceFormatted,
                                                dateOfPurchase: cubit
                                                    .productLastPrice
                                                    ?.dateOfPurchaseFormatted,
                                              ),
                                            ],
                                          ),
                                        const Gap(22),
                                        ProductDetailsDesktopDimensionsCard(
                                          product: cubit.product!,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Gap(22),
                            BlocProvider(
                              create: (context) => ProductsCarouselCubit(
                                typeCarouselProducts:
                                    TypeCarouselProducts.similar,
                                partnumber: cubit.product?.partNumber,
                              ),
                              child: GenericCarouselProductsWidget(
                                key: _similarProductsKey,
                                fromSimilar: true,
                                onHaveProducts: (isNotEmpty) {
                                  cubit.setHaveSimilarProducts(isNotEmpty);
                                },
                              ),
                            ),
                            if (cubit.haveApplicationsVehicle)
                              Column(
                                children: [
                                  const Gap(22),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 22.0,
                                    ),
                                    child: ApplicationTable(
                                      key: _applicationsVehicles,
                                      productApplications:
                                          cubit.applicationsVehiclesProducts,
                                    ),
                                  ),
                                ],
                              ),
                            const Gap(22),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 22.0),
                              child: Column(
                                children: [
                                  const Gap(22),
                                  if (cubit.productStorageAvailability == null)
                                    const SizedBox.shrink()
                                  else
                                    (state is ProductDetailsLoading &&
                                            state.isLoadingStorage)
                                        ? const ProductDetailsDesktopStockAvailabilityShimmer()
                                        : ProductDetailsDesktopStockAvailabilityTable(
                                            key: _productStorageAvailabilityKey,
                                            storageAvailability: cubit
                                                .productStorageAvailability!,
                                          ),
                                  const Gap(22),
                                  ProductDetailsDesktopTraitsTable(
                                    key: _productTraitsKey,
                                    product: cubit.product!,
                                  ),
                                  const Gap(22),
                                  ProductDetailsDesktopPartNumberHistoryTable(
                                    key: _productPartNumberHistoryKey,
                                    partNumberHistory: cubit.partNumberHistory,
                                  ),
                                  const Gap(64),
                                ],
                              ),
                            )
                          ],
                        ),
                        const Gap(80),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 0,
                right: 0,
                left: 0,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeInOut,
                  height:
                      (_isVisible && state is! ProductDetailsLoading) ? 150 : 0,
                  decoration: const BoxDecoration(
                    color: SoColor.card,
                    border: Border(
                      bottom: BorderSide(color: SoColor.border),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 38.0,
                      vertical: 12,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SelectionArea(
                          child: Text(
                            cubit.product!.name!,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: soFontFamily,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -.3,
                              color: SoColor.ink,
                            ),
                          ),
                        ),
                        const Gap(8),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            SelectableText.rich(
                              TextSpan(
                                text: 'Disponível: ',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface,
                                    ),
                                children: [
                                  TextSpan(
                                    text: cubit.product?.availableStorage
                                        .toString(),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            const Gap(12),
                            SelectableText.rich(
                              TextSpan(
                                text: 'Reservado: ',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface,
                                    ),
                                children: [
                                  TextSpan(
                                    text: cubit.product?.reservedStorage
                                        .toString(),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Gap(8),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedOpacity(
                              duration: const Duration(milliseconds: 350),
                              opacity: _isVisible ? 1 : 0,
                              child: TabBar(
                                controller: _tabController,
                                isScrollable: true,
                                dividerHeight: 0,
                                labelColor: SoColor.primary,
                                indicator: const BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                      color: SoColor.primary,
                                      width: 2,
                                    ),
                                  ),
                                ),
                                onTap: (index) {
                                  _navigateToSection(
                                    sectionsFiltered.elementAt(index),
                                  );
                                },
                                tabs: [
                                  if (cubit.haveSimilarProducts) ...[
                                    Tab(
                                      child: Text(
                                        'Produtos Similares',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .onSurface,
                                            ),
                                      ),
                                    ),
                                  ],
                                  if (cubit.haveApplicationsVehicle) ...[
                                    Tab(
                                      child: Text(
                                        'Aplicações',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .onSurface,
                                            ),
                                      ),
                                    ),
                                  ],
                                  if (cubit.productStorageAvailability !=
                                      null) ...[
                                    Tab(
                                      child: Text(
                                        'Estoque do Produto',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .onSurface,
                                            ),
                                      ),
                                    ),
                                  ],
                                  if (cubit.product != null &&
                                      cubit.product!.hasTraits) ...[
                                    Tab(
                                      child: Text(
                                        'Características do Produto',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .onSurface,
                                            ),
                                      ),
                                    ),
                                  ],
                                  if (cubit.partNumberHistory.isNotEmpty) ...[
                                    Tab(
                                      child: Text(
                                        'Histórico Part Number',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .onSurface,
                                            ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            Expanded(
                              child: AnimatedCrossFade(
                                layoutBuilder: (topChild, topChildKey,
                                        bottomChild, bottomChildKey) =>
                                    topChild,
                                duration: const Duration(milliseconds: 350),
                                crossFadeState: _isVisible
                                    ? CrossFadeState.showFirst
                                    : CrossFadeState.showSecond,
                                firstChild: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    if (!(getIt<OrderWalletCubit>()
                                        .hasValidActiveOrder))
                                      ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          maxWidth: 320,
                                        ),
                                        child: SoButton(
                                          label:
                                              'Crie um pedido para ver o preço',
                                          onPressed: () async {
                                            await cubit.addProduct(
                                              context,
                                              productId:
                                                  cubit.product!.id.toString(),
                                            );
                                          },
                                        ),
                                      )
                                    else ...[
                                      cubit.product!.price?.negotiationPrice !=
                                                  null &&
                                              cubit.product!.price!
                                                      .negotiationPrice! >
                                                  0
                                          ? ProductPriceInfo(
                                              price: cubit.product!.price!
                                                  .negotiationPrice,
                                              productPrice:
                                                  cubit.product!.price!,
                                              hasPromotion:
                                                  cubit.product?.promotion !=
                                                      null,
                                            )
                                          : SelectableText(
                                              'Preço não disponível',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .headlineMedium
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w600,
                                                    color: MaterialTheme
                                                        .lime500.value,
                                                    fontSize: 30,
                                                  ),
                                            ),
                                      if (cubit.product!.canAddToCart) ...[
                                        const Gap(22),
                                        ConstrainedBox(
                                          constraints: const BoxConstraints(
                                            maxWidth: 180,
                                          ),
                                          child: SoButton(
                                            height: 44,
                                            icon: Icons.add_shopping_cart,
                                            label: 'ADICIONAR',
                                            onPressed: () async {
                                              if (state
                                                  is ProductDetailsLoading) {
                                                return;
                                              }
                                              await cubit.addProduct(
                                                context,
                                                productId: cubit.product!.id
                                                    .toString(),
                                              );
                                            },
                                          ),
                                        ),
                                      ],
                                    ],
                                  ],
                                ),
                                secondChild: const SizedBox.shrink(),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
