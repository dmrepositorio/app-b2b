// Flutter imports:

import 'dart:developer';

import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/order/data/models/order_item_model.dart';
import 'package:app_jspecas/modules/order/domain/usecases/retrieve_active_order.dart';
import 'package:app_jspecas/modules/order/domain/usecases/retrieve_active_order_items.dart';
import 'package:app_jspecas/modules/order/domain/usecases/upsert_active_order_items.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_state.dart';
import 'package:app_jspecas/modules/product/data/models/product_last_price_model.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/search_result/search_result_cubit.dart';
import 'package:app_jspecas/modules/vehicle/data/models/product_vehicle_application_model.dart';
import 'package:app_jspecas/modules/product/domain/usecases/get_product_applications_vehicle.dart';
import 'package:app_jspecas/modules/product/domain/usecases/get_product_by_id.dart';
import 'package:app_jspecas/modules/product/domain/usecases/get_product_last_price.dart';
import 'package:jslabs_theme/widgets/primitives/modals/alerts/custom_bar.dart';
import 'package:app_jspecas/core/routes/app_router.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/orders/orders_cubit.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/order_header/order_header_modal.dart';
import 'package:app_jspecas/modules/order/presentation/widgets/orders/orders_choose_modal.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_details/product_details_add_item_modal.dart';
import 'package:flash/flash_helper.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:carousel_slider/carousel_controller.dart';
import 'package:dartz/dartz.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/clearance/domain/entities/clearance.dart';
import 'package:app_jspecas/modules/company/domain/entities/company.dart';
import 'package:app_jspecas/modules/company/domain/usecases/retrieve_company.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_item.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_item_result.dart';
import 'package:app_jspecas/modules/order/domain/usecases/upsert_order_item.dart';
import 'package:app_jspecas/modules/product/data/models/product_model.dart';
import 'package:app_jspecas/modules/product/domain/entities/part_number_history.dart';
import 'package:app_jspecas/modules/product/domain/entities/product.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_storage_availability.dart';
import 'package:app_jspecas/modules/product/domain/usecases/get_part_number_history_by_id.dart';
import 'package:app_jspecas/modules/product/domain/usecases/get_product_storage_availability_by_id.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/product_details/product_details_states.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

enum DiscountType { value, percentage }

class ProductDetailsCubit extends Cubit<ProductDetailsState> {
  late final UpsertOrderItem _upsertOrderItem;
  late final GetPartNumberHistoryById _getPartNumberHistoryById;
  late final GetProductStorageAvailabilityById
      _getProductStorageAvailabilityById;

  late final RetrieveCompany _retrieveCompany;
  late final GetProductById _getProductById;
  late final GetProductLastPrice _getProductLastPrice;
  late final GetProductApplicationsVehicle _getProductApplicationsVehicle;

  late final RetrieveActiveOrder _retrieveActiveOrder;
  late final RetrieveActiveOrderItems _retrieveActiveOrderItems;
  late final UpsertActiveOrderItems _upsertActiveOrderItems;

  late final TextEditingController _controller;
  late TextEditingController _discountController;
  late final CarouselSliderController _carouselController;
  late GlobalKey<FormState> _formKey;

  Product? product;
  late Product _candidateProduct;

  int _quantity = 1;
  int _imageCarouselIndex = 0;

  OrderItem? _orderItem;

  double _candidatePrice = 0;
  double _discountValue = 0;
  double _discountPercentage = 0;
  DiscountType _discountType = DiscountType.value;
  bool _haveSimilarProducts = false;
  ProductLastPriceModel? _productLastPrice;
  List<ProductVehicleApplicationModel> _applicationsVehiclesProducts = [];

  final List<PartNumberHistory> partNumberHistory = [];
  ProductStorageAvailability? productStorageAvailability;

  ProductDetailsCubit({
    required UpsertOrderItem upsertOrderItem,
    required GetPartNumberHistoryById getPartNumberHistoryById,
    required GetProductStorageAvailabilityById
        getProductStorageAvailabilityById,
    required RetrieveCompany retrieveCompany,
    required GetProductById getProductById,
    required TextEditingController controller,
    required TextEditingController discountController,
    required CarouselSliderController carouselController,
    required GlobalKey<FormState> formKey,
    required GetProductLastPrice getProductLastPrice,
    required GetProductApplicationsVehicle getProductApplications,
    required RetrieveActiveOrder retrieveActiveOrder,
    required RetrieveActiveOrderItems retrieveActiveOrderItems,
    required UpsertActiveOrderItems upsertActiveOrderItems,
  }) : super(ProductDetailsInitial()) {
    _upsertOrderItem = upsertOrderItem;
    _getPartNumberHistoryById = getPartNumberHistoryById;
    _getProductStorageAvailabilityById = getProductStorageAvailabilityById;
    _retrieveCompany = retrieveCompany;
    _getProductById = getProductById;
    _controller = controller;
    _discountController = discountController;
    _carouselController = carouselController;
    _formKey = formKey;
    _getProductLastPrice = getProductLastPrice;
    _getProductApplicationsVehicle = getProductApplications;
    _retrieveActiveOrder = retrieveActiveOrder;
    _retrieveActiveOrderItems = retrieveActiveOrderItems;
    _upsertActiveOrderItems = upsertActiveOrderItems;
  }

  int get quantity => _quantity;
  int get index => _imageCarouselIndex;
  bool get haveSimilarProducts => _haveSimilarProducts;

  bool get haveApplicationsVehicle => _applicationsVehiclesProducts.isNotEmpty;

  List<ProductVehicleApplicationModel> get applicationsVehiclesProducts =>
      _applicationsVehiclesProducts;

  double get totalPrice =>
      ((product?.price?.negotiationPrice ?? 0) * _quantity).toDouble();

  double get totalCandidatePrice =>
      ((_candidateProduct.price?.negotiationPrice ?? 0) * _quantity).toDouble();

  TextEditingController get controller => _controller;
  TextEditingController get discountController => _discountController;
  CarouselSliderController get carouselController => _carouselController;
  GlobalKey<FormState> get formKey => _formKey;

  bool get available => ((product?.availableStorage ?? 0)) > 0;

  ProductLastPriceModel? get productLastPrice => _productLastPrice;

  Product get candidateProduct => _candidateProduct;
  Company? get cachedCompany =>
      _retrieveCompany.call(NoParams()).getOrElse(() => null);

  OrderItem? get orderItem => _orderItem;

  double get discountValue => _discountValue;
  double get discountPercentage => _discountPercentage;
  DiscountType get discountType => _discountType;

  void setHaveSimilarProducts(bool haveSimilar) {
    _haveSimilarProducts = haveSimilar;
  }

  Future<void> loadProduct({
    required String productId,
    Product? product,
    bool loadHistory = true,
    bool loadStorage = false,
  }) async {
    emit(ProductDetailsLoading(
      isLoadingHistory: true,
      isLoadingStorage: true,
    ));

    if (product == null) {
      this.product = await searchProductById(id: productId);
    } else {
      this.product = product;
    }

    if (loadHistory && this.product?.origin == ProductOrigin.js) {
      final result = await _getPartNumberHistoryById(
        GetPartNumberHistoryByIdParams(productId: productId),
      );

      result.fold(
        (failure) {
          emit(
            ProductDetailsError(
              title: 'Erro ao carregar histórico de peças',
              message: Helpers.mapFailureToMessage(failure),
            ),
          );
        },
        (partNumberHistory) {
          this.partNumberHistory.clear();
          this.partNumberHistory.addAll(partNumberHistory);
        },
      );

      _searchProductLastPrice();
      _searchProductApplicationVehicle();

      emit(ProductDetailsLoading(
        isLoadingHistory: false,
        isLoadingStorage: true,
      ));
    }

    if (loadStorage && this.product?.origin == ProductOrigin.js) {
      final result = await _getProductStorageAvailabilityById(
        GetProductStorageAvailabilityByIdParams(productId: productId),
      );

      result.fold(
        (failure) {
          productStorageAvailability = null;
          log('erro on _getProductStorageAvailabilityById');

          emit(
            ProductDetailsChanged(
              quantity: _quantity,
              imageCarouselIndex: _imageCarouselIndex,
              totalPrice:
                  ((product ?? this.product)?.price?.negotiationPrice ?? 0) *
                      _quantity,
            ),
          );
        },
        (productStorageAvailabilityResult) {
          productStorageAvailability = productStorageAvailabilityResult;
          if (productStorageAvailability?.companyStorages != null) {
            productStorageAvailability?.companyStorages.sort(
              (a, b) => b.available.compareTo(a.available),
            );
          }
          emit(ProductDetailsLoading(
            isLoadingStorage: false,
            isLoadingHistory: false,
          ));
          emit(
            ProductDetailsChanged(
              quantity: _quantity,
              imageCarouselIndex: _imageCarouselIndex,
              totalPrice:
                  ((product ?? this.product)?.price?.negotiationPrice ?? 0) *
                      _quantity,
            ),
          );
        },
      );

      return;
    } else {
      productStorageAvailability = null;
    }

    emit(
      ProductDetailsChanged(
        quantity: _quantity,
        imageCarouselIndex: _imageCarouselIndex,
        totalPrice: ((product ?? this.product)?.price?.negotiationPrice ?? 0) *
            _quantity,
      ),
    );
  }

  void setCandidateProduct({
    required Product product,
    int? quantity,
    double? discountValue,
    double? discountPercentage,
    DiscountType? discountType,
    double? customPrice,
  }) {
    emit(ProductDetailsLoading());
    _candidateProduct = ProductModel.fromEntity(product);
    _quantity = _quantity > 1 ? _quantity : quantity ?? 1;
    _discountValue = discountValue ?? 0;
    _discountPercentage = discountPercentage ?? 0;
    _discountType = discountType ?? DiscountType.value;
    _controller.text = _quantity.toString();
    _candidateProduct.price?.negotiationPrice =
        customPrice ?? product.price!.negotiationPrice!.toDouble();

    if (_discountValue > 0) {
      _discountController.text = _discountValue.toString();
    } else if (_discountPercentage > 0) {
      _discountController.text = _discountPercentage.toInt().toString();
    }

    emit(
      ProductDetailsChanged(
        quantity: _quantity,
        imageCarouselIndex: _imageCarouselIndex,
        totalPrice: (this.product?.price?.negotiationPrice ?? 0) * _quantity,
      ),
    );
  }

  void changeDiscountType({required DiscountType type}) {
    emit(ProductDetailsLoading());
    _discountType = type;
    _discountController.clear();
    _discountValue = 0;
    _discountPercentage = 0;
    emit(
      ProductDetailsChanged(
        quantity: _quantity,
        imageCarouselIndex: _imageCarouselIndex,
        totalPrice: (product?.price?.negotiationPrice ?? 0) * _quantity,
      ),
    );
  }

  void changeCandidateProductPrice() {
    emit(ProductDetailsLoading());
    _candidateProduct.price?.negotiationPrice = _candidatePrice;
    emit(
      ProductDetailsChanged(
        quantity: _quantity,
        imageCarouselIndex: _imageCarouselIndex,
        totalPrice: (product?.price?.negotiationPrice ?? 0) * _quantity,
      ),
    );
  }

  void setCandidatePrice({required double price}) {
    emit(ProductDetailsLoading());
    _candidatePrice = price;
    emit(
      ProductDetailsChanged(
        quantity: _quantity,
        imageCarouselIndex: _imageCarouselIndex,
        totalPrice: (product?.price?.negotiationPrice ?? 0) * _quantity,
      ),
    );
  }

  void setDiscount({required double value}) {
    emit(ProductDetailsLoading());
    _discountValue = value;

    emit(
      ProductDetailsChanged(
        quantity: _quantity,
        imageCarouselIndex: _imageCarouselIndex,
        totalPrice: (product?.price?.negotiationPrice ?? 0) * _quantity,
      ),
    );
  }

  void setDiscountPercentage({required double value}) {
    emit(ProductDetailsLoading());
    _discountPercentage = value;
    emit(
      ProductDetailsChanged(
        quantity: _quantity,
        imageCarouselIndex: _imageCarouselIndex,
        totalPrice: (product?.price?.negotiationPrice ?? 0) * _quantity,
      ),
    );
  }

  void setQuantity({required int quantity}) {
    emit(ProductDetailsLoading());
    _quantity = quantity;
    _controller.text = _quantity.toString();
    emit(
      ProductDetailsChanged(
        quantity: _quantity,
        imageCarouselIndex: _imageCarouselIndex,
        totalPrice: (product?.price?.negotiationPrice ?? 0) * _quantity,
      ),
    );
  }

  void addQuantity({Product? product}) {
    if (_quantity >= ((product ?? this.product)?.availableStorage ?? 0)) {
      return;
    }
    emit(ProductDetailsLoading());
    _quantity++;
    emit(
      ProductDetailsChanged(
        quantity: _quantity,
        imageCarouselIndex: _imageCarouselIndex,
        totalPrice: (product?.price?.negotiationPrice ?? 0) * _quantity,
      ),
    );
  }

  void removeQuantity() {
    if (_quantity > 1) {
      emit(ProductDetailsLoading());
      _quantity--;
      emit(
        ProductDetailsChanged(
          quantity: _quantity,
          imageCarouselIndex: _imageCarouselIndex,
          totalPrice: (product?.price?.negotiationPrice ?? 0) * _quantity,
        ),
      );
    }
  }

  void changeImageCarousel({required int index}) {
    _imageCarouselIndex = index;
    emit(
      ProductDetailsChanged(
        quantity: _quantity,
        imageCarouselIndex: _imageCarouselIndex,
        totalPrice: (product?.price?.negotiationPrice ?? 0) * _quantity,
      ),
    );
  }

  Future<void> addOrderItem({
    required int orderId,
    int? sequence,
    Function(ProductDetailsError exception)? onException,
    Function(List<Clearance> clearances)? onClearances,
    Function(ProductDetailsError error)? onError,
  }) async {
    //handle the case where there is a exception
    //handle the case where clearances are generated
    //handle the case where the order item is successfully added
    final orderCubit = getIt<OrderWalletCubit>();

    emit(ProductDetailsLoading());

    late double discountValueToSend;
    late double discountPercentageToSend;

    if (_discountType == DiscountType.value) {
      discountValueToSend = _discountValue;
      //if the percentage is not sent, the margin is not calculated
      discountPercentageToSend =
          ((_discountValue / _candidateProduct.price!.negotiationPrice!) *
                  _quantity) *
              100;
    } else {
      discountValueToSend =
          (_candidateProduct.price!.negotiationPrice! * _quantity) *
              (_discountPercentage / 100);
      discountPercentageToSend = _discountPercentage;
    }

    final orderItem = OrderItem(
      orderId: orderId,
      sequence: sequence,
      product: product!,
      quantity: _quantity,
      discountValue: discountValueToSend,
      discountPercentage: discountPercentageToSend,
      price: candidateProduct.price!.negotiationPrice!.toDouble(),
      totalPrice: totalCandidatePrice,
    );

    final result = await _upsertOrderItem(
      UpsertOrderItemParams(
        orderItem: orderItem,
        status: orderCubit.order?.orderHeader.status,
      ),
    );

    result.fold(
      (exception) {
        if (Helpers.mapFailureToMessage(exception).contains('ORA')) {
          emit(
            ProductDetailsError(
              title: 'Erro ao adicionar item ao pedido',
              message: Helpers.mapFailureToMessage(exception),
              isException: true,
            ),
          );
          onException?.call(
            ProductDetailsError(
              title: 'Erro ao adicionar item ao pedido',
              message: Helpers.mapFailureToMessage(exception),
            ),
          );
        } else {
          emit(
            ProductDetailsError(
              title: 'Erro ao adicionar item ao pedido',
              message: Helpers.mapFailureToMessage(exception),
            ),
          );
          onError?.call(
            ProductDetailsError(
              title: 'Erro ao adicionar item ao pedido',
              message: Helpers.mapFailureToMessage(exception),
            ),
          );
        }
      },
      (result) {
        handleOrderItemResult(
            result: result, sequence: sequence, onClearances: onClearances);

        getIt<OrderWalletCubit>()
            .changeStage(OrderWalletStage.items.filteredIndex);
      },
    );
  }

  void handleOrderItemResult({
    required Either<List<Clearance>, OrderItemResult> result,
    int? sequence,
    Function(List<Clearance> clearances)? onClearances,
  }) {
    result.fold(
      (clearances) {
        emit(
          ProductDetailsChanged(
            quantity: _quantity,
            imageCarouselIndex: _imageCarouselIndex,
            totalPrice: (product?.price?.negotiationPrice ?? 0) * _quantity,
            clearances: clearances,
          ),
        );
        onClearances?.call(clearances);
      },
      (orderItemResult) {
        emit(
          ProductDetailsChanged(
            quantity: _quantity,
            imageCarouselIndex: _imageCarouselIndex,
            totalPrice: (product?.price?.negotiationPrice ?? 0) * _quantity,
            orderItemResult: orderItemResult,
          ),
        );
      },
    );

    if (sequence != null) {
      clear();
    }
  }

  Future<Product?> searchProductById({
    required String id,
  }) async {
    emit(ProductDetailsLoading(reload: true));
    final result = await _getProductById(
      GetProductByIdParams(
        productId: id,
        origin: RegExp(r'[a-zA-Z]').hasMatch(id)
            ? ProductOrigin.fraga
            : ProductOrigin.js,
      ),
    );

    return result.fold(
      (failure) {
        emit(
          ProductDetailsError(
            title: 'Erro ao buscar produto',
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
        return null;
      },
      (product) {
        if (product == null) {
          emit(
            ProductDetailsError(
              title: 'Erro ao buscar produto',
              message: 'Produto não encontrado',
            ),
          );
          return null;
        }

        return product;
      },
    );
  }

  Future<void> addProduct(BuildContext context,
      {required String productId}) async {
    final router = GoRouter.of(context);
    final orderWalletCubit = context.read<OrderWalletCubit>();
    final ordersCubit = context.read<OrdersCubit>();

    if ((orderWalletCubit.user?.profile?.isB2B ?? false) &&
        orderWalletCubit.activeOrder != null) {
      product ??= await searchProductById(
        id: productId,
      );
      setCandidateProduct(
        product: product!,
      );
      addOrderItem(
        orderId: orderWalletCubit.activeOrder!.id,
        sequence: null,
      );
      return;
    }

    if (ordersCubit.activeOrders.isEmpty) {
      await ordersCubit.loadOrders();
    }
    if (!context.mounted) return;
    bool hasError = false;
    bool newOrder = false;
    if (orderWalletCubit.activeOrder == null &&
        ordersCubit.activeOrders.isEmpty) {
      await OrderHeaderModal.show(context).then((value) {
        if (orderWalletCubit.activeOrder == null) {
          hasError = true;
          if (!context.mounted) return;
          context.showFlash<bool>(
            duration: const Duration(seconds: 10),
            builder: (context, controller) {
              return CustomBar(
                title: 'Nenhum pedido ativo',
                message: 'Crie um pedido para adicionar produtos',
                icon: Icons.warning_amber_rounded,
                controller: controller,
              );
            },
          );

          return;
        }
        newOrder = true;
      });
    } else if (orderWalletCubit.activeOrder == null &&
        ordersCubit.activeOrders.isNotEmpty) {
      await OrdersChooseModal.show(
        context: context,
      ).then((value) {
        if (orderWalletCubit.activeOrder == null) {
          hasError = true;
          if (!context.mounted) return;
          context.showFlash<bool>(
            duration: const Duration(seconds: 10),
            builder: (context, controller) {
              return CustomBar(
                title: 'Nenhum pedido ativo',
                message: 'Crie um pedido para adicionar produtos',
                icon: Icons.warning_amber_rounded,
                controller: controller,
              );
            },
          );

          return;
        }
        newOrder = true;
      });
    }

    if (hasError) return;

    if (!context.mounted) return;

    if (newOrder) {
      clear();
      final newProduct = await searchProductById(
        id: productId,
      );
      while (router.canPop()) {
        router.pop();
      }

      if (newProduct == null) return;
      router.pushRoute(
        AppRoutes.productDetails,
        pathParameters: {'id': newProduct.id.toString()},
        extra: {
          'triggerModal': true,
        },
      );
      return;
    }

    setCandidateProduct(
      product: product!,
    );
    await ProductDetailsAddItemModal.show(context).then((value) {
      clear();
    });
  }

  Future<void> _searchProductLastPrice() async {
    _productLastPrice = null;

    if (!(getIt<MenuCubit>().user?.profile?.isB2B ?? true)) {
      final result = await _getProductLastPrice(
        GetProductLastPriceParams(
          productId: (product?.id ?? '').toString(),
          customerId:
              getIt<OrderWalletCubit>().activeOrder?.customerId.toString() ??
                  '',
        ),
      );

      result.fold(
        (failure) {
          log('Failed on request product last price (_searchProductLastPrice) $failure');
        },
        (lastPrice) {
          _productLastPrice = ProductLastPriceModel.fromEntity(lastPrice);
        },
      );
    }
  }

  Future<void> _searchProductApplicationVehicle() async {
    _applicationsVehiclesProducts.clear();

    final result = await _getProductApplicationsVehicle(
      GetProductApplicationsVehicleParams(
        partNumber: product?.partNumber ?? '',
      ),
    );

    result.fold(
      (failure) {
        log('Failed on request application vehicles (_searchProductApplicationVehicle)');
      },
      (applications) {
        _applicationsVehiclesProducts = applications.map(
          (e) {
            return ProductVehicleApplicationModel.fromEntity(e);
          },
        ).toList();
      },
    );
  }

  void clear() {
    _discountController.clear();
    _controller.clear();
    _quantity = 1;
    _imageCarouselIndex = 0;
    _candidatePrice = 0;
    _discountValue = 0;
    _discountPercentage = 0;
    _discountType = DiscountType.value;
  }

  Future<void> addProductToQuickCart({
    required ProductModel product,
    Function(ProductDetailsError exception)? onException,
    Function()? onSuccess,
  }) async {
    final activeOrder = _retrieveActiveOrder.call(NoParams()).getOrElse(
          () => null,
        );
    if (activeOrder == null) {
      onException?.call(
        ProductDetailsError(
          title: 'Erro ao adicionar produto ao carrinho',
          message: 'Nenhum pedido ativo encontrado',
        ),
      );
      return;
    }

    final quantity = getIt<SearchResultCubit>().getProductQuantity(product.id);

    if (quantity == 0) {
      onException?.call(
        ProductDetailsError(
          title: 'Erro ao adicionar produto ao carrinho',
          message: 'Quantidade inválida',
        ),
      );
      return;
    }

    if (product.availableStorage < quantity) {
      onException?.call(
        ProductDetailsError(
          title: 'Erro ao adicionar produto ao carrinho',
          message: 'Quantidade acima do estoque disponível',
        ),
      );
      return;
    }

    final activeOrderItems =
        _retrieveActiveOrderItems.call(NoParams()).getOrElse(
              () => [],
            );

    late final OrderItem orderItem;

    // Check if the order item already exists in the active order, if so, update the quantity and the total price
    // Otherwise, add the new order item to the active order

    if (activeOrderItems.any((item) => item.product.id == product.id) == true) {
      final existingOrderItem = activeOrderItems.firstWhere(
        (item) => item.product.id == product.id,
      );

      //if the quantity is above the available storage, set the quantity to the available storage
      if (existingOrderItem.quantity + quantity > (product.availableStorage)) {
        onException?.call(
          ProductDetailsError(
            title: 'Erro ao adicionar produto ao carrinho',
            message:
                'Quantidade acima do estoque disponível, quantidade atual: ${existingOrderItem.quantity}, quantidade máxima: ${product.availableStorage}',
          ),
        );
        return;
      }

      orderItem = OrderItem(
        orderId: activeOrder.id,
        product: product,
        quantity: existingOrderItem.quantity + quantity,
        discountValue: 0,
        discountPercentage: 0,
        price: product.price?.priceValue ?? 0,
        totalPrice: (product.price?.priceValue ?? 0) *
            (existingOrderItem.quantity + quantity),
      );

      activeOrderItems.removeWhere(
        (item) => item.product.id == product.id,
      );
      activeOrderItems.add(OrderItemModel.fromEntity(entity: orderItem));
    } else {
      orderItem = OrderItem(
        orderId: activeOrder.id,
        product: product,
        quantity: quantity,
        discountValue: 0,
        discountPercentage: 0,
        price: product.price?.priceValue ?? 0,
        totalPrice: (product.price?.priceValue ?? 0) * quantity,
      );

      activeOrderItems.add(OrderItemModel.fromEntity(entity: orderItem));
    }

    final result = await _upsertActiveOrderItems(
      UpsertActiveOrderItemsParams(
        orderItems: activeOrderItems
            .map(
              (e) => OrderItemModel.fromEntity(entity: e),
            )
            .toList(),
      ),
    );

    result.fold(
      (failure) {
        onException?.call(
          ProductDetailsError(
            title: 'Erro ao adicionar produto ao carrinho',
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
      },
      (success) {
        onSuccess?.call();
      },
    );
  }

  Future<void> quickAdd({
    required ProductModel product,
    Function(ProductDetailsError exception)? onException,
    Function()? onSuccess,
  }) async {
    emit(ProductDetailsLoading());
    final orderItem = OrderItem(
      orderId: getIt<OrderWalletCubit>().activeOrder?.id ?? 0,
      product: product,
      quantity: 1,
      discountValue: 0,
      discountPercentage: 0,
      price: product.price?.priceValue ?? 0,
      totalPrice: (product.price?.priceValue ?? 0) * 1,
    );

    final result = await _upsertOrderItem(
      UpsertOrderItemParams(
        orderItem: orderItem,
        status: getIt<OrderWalletCubit>().order?.orderHeader.status,
      ),
    );

    result.fold(
      (failure) {
        onException?.call(
          ProductDetailsError(
            title: 'Erro ao adicionar produto ao carrinho',
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
      },
      (success) {
        onSuccess?.call();
      },
    );
  }
}
