// Dart imports:
import 'dart:developer';

// Flutter imports:
import 'package:app_jspecas/modules/favorite/presentation/bloc/favorite_cubit.dart';
import 'package:app_jspecas/modules/favorite/presentation/bloc/favorite_state.dart';
import 'package:app_jspecas/modules/favorite/presentation/widgets/favorite_button.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/products_carousel/products_carousel_cubit.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/carousel_products/generic_carousel_products.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_application/application_table.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_details_last_price.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_card/chip_promotion.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_quantity_selector.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:flash/flash_helper.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:jslabs_theme/widgets/primitives/base_circular_loading_indicator.dart';
import 'package:jslabs_theme/widgets/primitives/base_error_refresh_display.dart';
import 'package:jslabs_theme/widgets/primitives/base_linear_loading_indicator.dart';
import 'package:jslabs_theme/widgets/primitives/modals/alerts/custom_bar.dart';
import 'package:jslabs_theme/widgets/responsive/responsive_builder.dart';
import 'package:app_jspecas/core/presentation/bloc/search_bar/search_bar_cubit.dart';
import 'package:app_jspecas/core/routes/so_route_chrome.dart';
import 'package:app_jspecas/core/ui/social_ui.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_wallet/order_wallet_button.dart';
import 'package:app_jspecas/core/routes/app_router.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/product_details/product_details_cubit.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/product_details/product_details_states.dart';
import 'package:app_jspecas/modules/product/presentation/pages/product_details_page_desktop.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_details/part_number_history_modal.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_details/product_clearances_modal.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_details/product_details_add_button.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_details/product_details_add_item_modal.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_details/product_details_image_carousel.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_details/product_exception_modal.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_details/product_storage_availability_modal.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_details/product_traits_modal.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_price_info.dart';

class ProductDetailsPage extends StatefulWidget {
  final String productId;
  final bool triggerModal;
  final bool reloadPdp;

  const ProductDetailsPage({
    super.key,
    this.triggerModal = false,
    required this.productId,
    this.reloadPdp = false,
  });

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  bool _modalTriggered = false;
  late final ProductDetailsCubit cubit;

  static const _meta = TextStyle(
    fontFamily: soFontFamily,
    fontSize: 13,
    color: SoColor.muted,
  );

  static const _ficha = TextStyle(
    fontFamily: soFontFamily,
    fontSize: 14,
    height: 1.4,
    color: SoColor.ink,
  );

  /// Topo do kit no lugar do SearchTopBar: voltar (limpando a busca, como
  /// antes), lupa para a tela de busca e o botão do carrinho.
  SoHeader _header(BuildContext context) {
    final spec = soChromeFor(name: AppRoutes.productDetails.name);
    final searchBarCubit = context.read<SearchBarCubit>();
    return SoHeader(
      title: spec.title,
      kind: spec.kind,
      showBack: spec.showBack,
      onBack: () {
        context.pop();
        searchBarCubit.searchResultFocusNode.unfocus();
        searchBarCubit.resetHistory();
        searchBarCubit.controller.clear();
      },
      actions: [
        SoHeaderAction(
          id: 'search',
          icon: Icons.search_rounded,
          label: 'Buscar produtos',
          onTap: () => context.pushNamed(AppRoutes.search.name),
        ),
      ],
      mark: const Hero(
        tag: 'order_wallet_button',
        child: OrderWalletButton(),
      ),
    );
  }

  @override
  void initState() {
    cubit = context.read<ProductDetailsCubit>();

    cubit.loadProduct(
      productId: widget.productId,
      loadHistory: true,
      loadStorage: true,
    );

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final orderWalletCubit = context.read<OrderWalletCubit>();

    if (widget.reloadPdp) {
      cubit.loadProduct(
        productId: widget.productId,
        loadHistory: true,
        loadStorage: true,
      );
    }

    double bottomSheetHeight = MediaQuery.of(context).size.height * 0.20;
    return SafeArea(
      top: false,
      child: BlocConsumer<ProductDetailsCubit, ProductDetailsState>(
        listener: (context, state) async {
          if (state is ProductDetailsChanged && state.orderItemResult != null) {
            context.showFlash<bool>(
              duration: const Duration(seconds: 10),
              builder: (context, controller) {
                return CustomBar(
                  title: Helpers.isOrder(
                          orderWalletCubit.order?.orderHeader.operation?.id)
                      ? 'Produto adicionado ao pedido'
                      : 'Produto adicionado ao orçamento',
                  message: 'Produto adicionado com sucesso',
                  showDetails: false,
                  icon: Icons.check_circle,
                  controller: controller,
                  type: CustomBarType.success,
                  trailing: Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: MaterialTheme.lime500.value,
                  ),
                  onTap: () {
                    controller.dismiss();
                    if (orderWalletCubit.activeOrder == null) {
                      return;
                    }
                    orderWalletCubit.loadOrder(loadOrderInfo: false);
                    GoRouter.of(context).pushRoute(
                      AppRoutes.orderWallet,
                      pathParameters: {
                        'id': orderWalletCubit.activeOrder!.id.toString(),
                      },
                      extra: {
                        'orderId': orderWalletCubit.activeOrder?.id,
                      },
                    );
                  },
                );
              },
            );
          }

          if (state is ProductDetailsChanged && state.clearances.isNotEmpty) {
            await ProductClearancesModal.show(
              context: context,
              clearances: state.clearances,
            );
          }

          if (state is ProductDetailsError && state.isException) {
            if (!context.mounted) return;
            await ProductExceptionModal.show(
              context: context,
              message: state.message,
              title: state.title,
            );
          }

          if (state is ProductDetailsError && !state.isException) {
            if (!context.mounted) return;
            context.showFlash<bool>(
              duration: const Duration(seconds: 10),
              builder: (context, controller) {
                return CustomBar(
                  title: state.title,
                  message: state.message,
                  icon: Icons.warning_amber_rounded,
                  controller: controller,
                );
              },
            );
          }
        },
        builder: (context, state) {
          log('ProductDetailsPage: ${state.runtimeType}');

          if (state is ProductDetailsChanged && cubit.product == null) {
            return BaseErrorRefreshDisplay(
              message: 'Erro ao carregar produto',
              onConfirm: () {
                cubit.loadProduct(
                  productId: widget.productId,
                  loadHistory: true,
                  loadStorage: true,
                );
              },
            );
          }

          if (state is ProductDetailsLoading && state.reload) {
            if (MaterialTheme.isCompactScreen(context)) {
              return Scaffold(
                backgroundColor: SoColor.background,
                appBar: _header(context),
                body: const BaseCircularLoadingIndicator(),
              );
            }
            return const BaseCircularLoadingIndicator();
          }

          if (!_modalTriggered) {
            if (widget.triggerModal) {
              final cubit = context.read<ProductDetailsCubit>();
              _modalTriggered = true;
              WidgetsBinding.instance.addPostFrameCallback((_) async {
                cubit.setCandidateProduct(
                  product: cubit.product!,
                );
                await ProductDetailsAddItemModal.show(context);
              });
            }
          }

          return ResponsiveBuilder(
            mobileChild: Scaffold(
              resizeToAvoidBottomInset: false,
              backgroundColor: SoColor.background,
              appBar: _header(context),
              body: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    color: SoColor.background,
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          if (cubit.product?.images == null ||
                              cubit.product!.images!.isEmpty)
                            const Gap(16),
                          Stack(
                            children: [
                              ProductDetailsImageCarousel(
                                productImages: cubit.product!.images!,
                              ),
                              Positioned(
                                top: 16,
                                right: 16,
                                child:
                                    BlocBuilder<FavoriteCubit, FavoriteState>(
                                  builder: (context, state) {
                                    final searchResultCubit =
                                        context.read<FavoriteCubit>();
                                    return FavoriteButton(
                                      isFavorite:
                                          searchResultCubit.isProductInWishList(
                                        productId: widget.productId,
                                      ),
                                      onPressed: () async {
                                        await searchResultCubit
                                            .addProductToWishList(
                                          product: cubit.product!,
                                        );
                                      },
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                          const Gap(6),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 8),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      cubit.product?.promotion != null &&
                                              cubit.product!.promotion!
                                                  .isEmptyPromotion
                                          ? const ChipPromotion(
                                              oldPromotionChip: true,
                                            )
                                          : SizedBox.fromSize(
                                              size: const Size(0, 33),
                                            ),
                                    ],
                                  ),
                                ),
                                const Gap(6),
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 8),
                                  child: SoCard(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          cubit.product!.name ?? '',
                                          style: const TextStyle(
                                            fontFamily: soFontFamily,
                                            fontSize: 20,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: -.3,
                                            color: SoColor.ink,
                                          ),
                                        ),
                                        const Gap(4),
                                        Text(
                                          cubit.product!
                                                  .complementaryDescription ??
                                              'Nenhuma descrição disponível',
                                          style: const TextStyle(
                                            fontFamily: soFontFamily,
                                            fontSize: 15,
                                            height: 1.4,
                                            color: SoColor.ink,
                                          ),
                                        ),
                                        const Gap(4),
                                        Text(
                                          'Código do produto: ${cubit.product!.id}',
                                          style: _meta,
                                        ),
                                        const Gap(4),
                                        Text(
                                          'Part Number: ${cubit.product!.partNumber}',
                                          style: _meta,
                                        ),
                                        const Gap(4),
                                        Text(
                                          'Ref. Fornecedor: ${cubit.product!.auxiliaryReference}',
                                          style: _meta,
                                        ),
                                        const Gap(4),
                                        Text(
                                          'NCM: ${cubit.product!.ncm}',
                                          style: _meta,
                                        ),
                                        const Gap(8),
                                        if (!(getIt<OrderWalletCubit>()
                                            .hasValidActiveOrder)) ...[
                                          SoButton(
                                            label:
                                                'Crie um pedido para ver o preço',
                                            onPressed: () async {
                                              await cubit.addProduct(
                                                context,
                                                productId: cubit.product!.id
                                                    .toString(),
                                              );
                                            },
                                          ),
                                        ] else if (cubit.product?.price
                                                    ?.negotiationPrice !=
                                                null &&
                                            cubit.product!.price!
                                                    .negotiationPrice! >
                                                0) ...[
                                          ProductPriceInfo(
                                            price: cubit.product!.price
                                                ?.negotiationPrice,
                                            productPrice: cubit.product?.price,
                                            hasPromotion:
                                                cubit.product?.promotion !=
                                                    null,
                                          ),
                                          if (cubit.product?.price
                                                  ?.description !=
                                              null)
                                            Text(
                                              cubit
                                                  .product!.price!.description!,
                                              // product.price!.description,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelSmall
                                                  ?.copyWith(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w500,
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .onSurface,
                                                  ),
                                            ),
                                        ] else
                                          const SizedBox.shrink(),
                                      ],
                                    ),
                                  ),
                                ),
                                if (cubit.productLastPrice != null &&
                                    cubit.productLastPrice!.isValidLastPrice &&
                                    orderWalletCubit.hasValidActiveOrder &&
                                    !(getIt<MenuCubit>().user?.profile?.isB2B ??
                                        true))
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8),
                                    child: Column(
                                      children: [
                                        const Gap(10),
                                        ProductDetailsLastPrice(
                                          clientName: orderWalletCubit
                                              .activeOrder?.corporativeName,
                                          orderId: cubit.productLastPrice?.id
                                              .toString(),
                                          productName: cubit.product?.name,
                                          quantity: cubit
                                              .productLastPrice?.quantity
                                              .toString(),
                                          unitPrice: cubit.productLastPrice
                                              ?.unityPriceFormatted,
                                          dateOfPurchase: cubit.productLastPrice
                                              ?.dateOfPurchaseFormatted,
                                        ),
                                      ],
                                    ),
                                  ),
                                const Gap(15),
                                BlocProvider(
                                  create: (context) => ProductsCarouselCubit(
                                    typeCarouselProducts:
                                        TypeCarouselProducts.similar,
                                    partnumber: cubit.product?.partNumber,
                                  ),
                                  child: GenericCarouselProductsWidget(
                                    fromSimilar: true,
                                    shimmerCount: 7,
                                    onHaveProducts: (isNotEmpty) {
                                      cubit.setHaveSimilarProducts(isNotEmpty);
                                    },
                                  ),
                                ),
                                if (cubit
                                    .applicationsVehiclesProducts.isNotEmpty)
                                  Column(
                                    children: [
                                      const Gap(15),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                        ),
                                        child: ApplicationTable(
                                          productApplications: cubit
                                              .applicationsVehiclesProducts,
                                        ),
                                      ),
                                    ],
                                  ),
                                const Gap(15),
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 8),
                                  child: Column(
                                    children: [
                                      if (cubit.product!.filialStorage !=
                                              null &&
                                          ((cubit.product!.availableStorage >
                                              0)))
                                        SoCard(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              SoSectionLabel(
                                                'Estoque da Filial: ${getIt<ProductDetailsCubit>().cachedCompany?.shortName}',
                                              ),
                                              const Gap(10),
                                              Row(
                                                children: [
                                                  RichText(
                                                    text: TextSpan(
                                                      text: 'Disponível: ',
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .bodySmall
                                                          ?.copyWith(
                                                            color: Theme.of(
                                                                    context)
                                                                .colorScheme
                                                                .onSurface,
                                                          ),
                                                      children: [
                                                        TextSpan(
                                                          text: cubit.product
                                                              ?.availableStorage
                                                              .toString(),
                                                          style:
                                                              Theme.of(context)
                                                                  .textTheme
                                                                  .bodySmall
                                                                  ?.copyWith(
                                                                    color: Theme.of(
                                                                            context)
                                                                        .colorScheme
                                                                        .primary,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600,
                                                                  ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  const Gap(8),
                                                  RichText(
                                                    text: TextSpan(
                                                      text: 'Reservado: ',
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .bodySmall
                                                          ?.copyWith(
                                                            color: Theme.of(
                                                                    context)
                                                                .colorScheme
                                                                .onSurface,
                                                          ),
                                                      children: [
                                                        TextSpan(
                                                          text: cubit.product!
                                                              .reservedStorage
                                                              .toString(),
                                                          style:
                                                              Theme.of(context)
                                                                  .textTheme
                                                                  .bodySmall
                                                                  ?.copyWith(
                                                                    color: Theme.of(
                                                                            context)
                                                                        .colorScheme
                                                                        .primary,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600,
                                                                  ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        )
                                      else
                                        const SoNotice(
                                          icon: Icons.inventory_2_outlined,
                                          text: 'Estoque indisponível',
                                        ),
                                      const Gap(15),
                                      if (((getIt<MenuCubit>()
                                                  .user
                                                  ?.profile
                                                  ?.isB2B) ??
                                              false) &&
                                          cubit.product != null &&
                                          cubit.product!.hasStorage) ...[
                                        SoCard(
                                          child: Row(
                                            children: [
                                              const SoSectionLabel(
                                                  'Quantidade'),
                                              const Spacer(),
                                              BlocBuilder<ProductDetailsCubit,
                                                  ProductDetailsState>(
                                                builder: (context, state) {
                                                  int quantity = 0;

                                                  if (state
                                                      is ProductDetailsInitial) {
                                                    quantity = 1;
                                                  } else if (state
                                                      is ProductDetailsChanged) {
                                                    quantity = state.quantity;
                                                  } else {
                                                    quantity = cubit.quantity;
                                                  }

                                                  return ProductQuantitySelector(
                                                    shouldRemove: false,
                                                    enabled: true,
                                                    isReadOnly: false,
                                                    quantity: quantity,
                                                    isTextEditable: true,
                                                    onQuantityChange: (value) {
                                                      cubit.setQuantity(
                                                          quantity: value);
                                                    },
                                                    availableQuantity: cubit
                                                        .product!
                                                        .availableStorage
                                                        .toInt(),
                                                    onAdd: () =>
                                                        cubit.addQuantity(
                                                            product:
                                                                cubit.product!),
                                                    onRemove:
                                                        cubit.removeQuantity,
                                                  );
                                                },
                                              ),
                                            ],
                                          ),
                                        ),
                                        const Gap(15),
                                      ],
                                      SoCard(
                                        child: Row(
                                          children: [
                                            const Expanded(
                                              child: SoSectionLabel(
                                                'Estoque de Outras Filiais',
                                              ),
                                            ),
                                            TextButton(
                                              onPressed: () async =>
                                                  await ProductStorageAvailabilityModal
                                                      .show(
                                                context,
                                                productStorageAvailability: context
                                                    .read<ProductDetailsCubit>()
                                                    .productStorageAvailability,
                                              ),
                                              child: (state
                                                          is ProductDetailsLoading &&
                                                      state.isLoadingStorage)
                                                  ? const SizedBox(
                                                      height: 18,
                                                      width: 18,
                                                      child:
                                                          BaseCircularLoadingIndicator(
                                                        strokeWidth: 3,
                                                      ))
                                                  : AutoSizeText(
                                                      'Ver mais',
                                                      maxLines: 1,
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .bodyMedium
                                                          ?.copyWith(
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color:
                                                                SoColor.primary,
                                                          ),
                                                    ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Gap(15),
                                      ExpansionTile(
                                        backgroundColor: SoColor.card,
                                        collapsedBackgroundColor: SoColor.card,
                                        initiallyExpanded: true,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                              SoRadius.md),
                                          side: const BorderSide(
                                            color: SoColor.border,
                                          ),
                                        ),
                                        collapsedShape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                              SoRadius.md),
                                          side: const BorderSide(
                                            color: SoColor.border,
                                          ),
                                        ),
                                        iconColor: SoColor.primary,
                                        collapsedIconColor: SoColor.primary,
                                        tilePadding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                        ),
                                        childrenPadding: const EdgeInsets.only(
                                          left: 14,
                                          right: 14,
                                          bottom: 14,
                                        ),
                                        title: const SoSectionLabel(
                                          'Informações do Produto',
                                        ),
                                        expandedCrossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          SizedBox(
                                            width: double.infinity,
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                if (cubit.product!.brand !=
                                                    null) ...[
                                                  Text(
                                                    'Marca: ${cubit.product!.brand?.description}',
                                                    style: _ficha,
                                                  ),
                                                  const Gap(8),
                                                ],
                                                if (cubit
                                                        .product!
                                                        .physicalCharacteristics
                                                        ?.height !=
                                                    null) ...[
                                                  Text(
                                                    'Altura: ${cubit.product!.physicalCharacteristics?.height} ${cubit.product!.physicalCharacteristics?.dimensionUnit}',
                                                    style: _ficha,
                                                  ),
                                                  const Gap(8),
                                                ],
                                                if (cubit
                                                        .product!
                                                        .physicalCharacteristics
                                                        ?.width !=
                                                    null) ...[
                                                  Text(
                                                    'Largura: ${cubit.product!.physicalCharacteristics?.width} ${cubit.product!.physicalCharacteristics?.dimensionUnit}',
                                                    style: _ficha,
                                                  ),
                                                  const Gap(8),
                                                ],
                                                if (cubit
                                                        .product!
                                                        .physicalCharacteristics
                                                        ?.thickness !=
                                                    null) ...[
                                                  Text(
                                                    'Espessura: ${cubit.product!.physicalCharacteristics?.thickness} ${cubit.product!.physicalCharacteristics?.dimensionUnit}',
                                                    style: _ficha,
                                                  ),
                                                  const Gap(8),
                                                ],
                                                if (cubit
                                                        .product!
                                                        .physicalCharacteristics
                                                        ?.grossWeight !=
                                                    null) ...[
                                                  Text(
                                                    'Peso Bruto: ${cubit.product!.physicalCharacteristics?.grossWeight} ${cubit.product!.physicalCharacteristics?.weightUnit}',
                                                    style: _ficha,
                                                  ),
                                                  const Gap(8),
                                                ],
                                                if (cubit
                                                        .product!
                                                        .physicalCharacteristics
                                                        ?.packageQuantity !=
                                                    null) ...[
                                                  Text(
                                                    'Peso Líquido: ${cubit.product!.physicalCharacteristics?.netWeight} ${cubit.product!.physicalCharacteristics?.weightUnit}',
                                                    style: _ficha,
                                                  ),
                                                  const Gap(8),
                                                ],
                                                if (cubit
                                                        .product!
                                                        .physicalCharacteristics
                                                        ?.packageQuantity !=
                                                    null) ...[
                                                  Text(
                                                    'Embalagem: ${cubit.product!.physicalCharacteristics?.packageQuantity} ${cubit.product!.physicalCharacteristics?.unit}',
                                                    style: _ficha,
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const Gap(15),
                                      SoCard(
                                        child: Row(
                                          children: [
                                            const Expanded(
                                              child: SoSectionLabel(
                                                'Características',
                                              ),
                                            ),
                                            TextButton(
                                              onPressed: () async =>
                                                  await ProductTraitsModal.show(
                                                context,
                                                product: cubit.product!,
                                              ),
                                              child: Text(
                                                'Ver mais',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodyMedium
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: SoColor.primary,
                                                    ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Gap(15),
                                      SoCard(
                                        child: Row(
                                          children: [
                                            const Expanded(
                                              child: SoSectionLabel(
                                                'Histórico Part Number',
                                              ),
                                            ),
                                            TextButton(
                                              onPressed: () async =>
                                                  await PartNumberHistoryModal
                                                      .show(
                                                context,
                                                partNumberHistory: context
                                                    .read<ProductDetailsCubit>()
                                                    .partNumberHistory,
                                              ),
                                              child: state
                                                          is ProductDetailsLoading &&
                                                      state.isLoadingHistory
                                                  ? const SizedBox(
                                                      height: 18,
                                                      width: 18,
                                                      child:
                                                          BaseCircularLoadingIndicator(
                                                        strokeWidth: 3,
                                                      ))
                                                  : AutoSizeText(
                                                      'Ver mais',
                                                      maxLines: 1,
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .bodyMedium
                                                          ?.copyWith(
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color:
                                                                SoColor.primary,
                                                          ),
                                                    ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              ],
                            ),
                          ),
                          SizedBox(
                            height: bottomSheetHeight,
                          ),
                        ],
                      ),
                    ),
                  ),
                  (state is ProductDetailsLoading && state.reload) &&
                          !widget.triggerModal
                      ? Positioned.fill(
                          child: Container(
                            color: Colors.black.withOpacity(0.1),
                            child: const BaseCircularLoadingIndicator(),
                          ),
                        )
                      : const SizedBox.shrink(),
                ],
              ),
              floatingActionButton: cubit.product != null &&
                      cubit.product!.canAddToCart
                  ? ProductDetailsAddButton(
                      floatingActionButtonChild: state
                                  is ProductDetailsLoading &&
                              (!state.isLoadingStorage &&
                                  !state.isLoadingHistory)
                          ? FittedBox(
                              fit: BoxFit.scaleDown,
                              child: SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  color: Theme.of(context).colorScheme.surface,
                                ),
                              ),
                            )
                          : null,
                      productId: widget.productId,
                    )
                  : null,
            ),
            desktopChild: BaseLinearLoadingIndicatorWrapper(
              isLoading: state is ProductDetailsLoading,
              child: const ProductDetailsPageDesktop(),
            ),
          );
        },
      ),
    );
  }
}
