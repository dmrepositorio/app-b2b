// Dart imports:
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:math' show pow, min, max;

// Flutter imports:
import 'package:app_jspecas/app.dart';
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/config/environment_config.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:app_jspecas/modules/order/domain/entities/data_pdf.dart';
import 'package:app_jspecas/modules/order/presentation/bloc/order_wallet/order_wallet_state.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_listing.dart';
import 'package:app_jspecas/modules/product/presentation/bloc/search_result/search_result_cubit.dart';
import 'package:app_jspecas/modules/product/presentation/pages/product_details_page_desktop.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:brasil_fields/brasil_fields.dart';
import 'package:dartz/dartz.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/modules/order/domain/entities/order_listing.dart';
import 'package:app_jspecas/modules/product/domain/usecases/search_products.dart';
import 'package:jslabs_theme/widgets/primitives/base_button.dart';
import 'package:open_filex/open_filex.dart';
import 'package:universal_html/html.dart' as html;

class Helpers {
  static double getHeightByTextScale({
    required double baseHeight,
    required double fontSize,
    required BuildContext context,
  }) {
    final double textScale = MediaQuery.of(context).textScaler.scale(fontSize);

    if (textScale <= 1) {
      return baseHeight;
    }

    return baseHeight * textScale;
  }

  static List<OrderWalletStage> orderStageFiltered(
    List<OrderWalletStage?> stageToFilter,
  ) {
    List<OrderWalletStage> stageList = OrderWalletStage.values.toList();

    for (final stage in stageToFilter) {
      if (stage != null) {
        stageList.removeAt(stage.index);
      }
    }

    return stageList;
  }

  static List<ProductDetailsPageDesktopSections> sectionsPdpFiltered(
    List<ProductDetailsPageDesktopSections?> sectionsFilter,
  ) {
    List<ProductDetailsPageDesktopSections> sectionsList =
        ProductDetailsPageDesktopSections.values.toList();

    for (final section in sectionsFilter) {
      if (section != null) {
        sectionsList.removeAt(section.index);
      }
    }

    return sectionsList;
  }

  static Map<String, dynamic> convertConference(String statusConf) {
    switch (statusConf) {
      case "NULL":
        return {
          'status': "ORÇ./PED. NÃO CONFIRMADO",
          'color': Colors.red,
        };
      case "F":
        return {
          'status': "FINALIZADO OK",
          'color': Colors.green,
        };
      case "A":
        return {
          'status': "EM ANDAMENTO",
          'color': Colors.orange,
        };
      case "AC":
        return {
          'status': "AGUARDANDO CONFERÊNCIA",
          'color': Colors.orange,
        };
      case "AL":
        return {
          'status': "AGUARDANDO LIBERAÇÃO P/ CONFERÊNCIA",
          'color': Colors.orange,
        };
      case "C":
        return {
          'status': "AGUARDANDO LIBERAÇÃO DE CORTE",
          'color': Colors.orange,
        };
      case "D":
        return {
          'status': "FINALIZADA DIVERGENTE",
          'color': Colors.yellow,
        };
      case "R":
        return {
          'status': "AGUARDANDO RECONTAGEM",
          'color': Colors.orange,
        };
      case "RA":
        return {
          'status': "RECONTAGEM EM ANDAMENTO",
          'color': Colors.orange,
        };
      case "RD":
        return {
          'status': "RECONTAGEM FINALIZADA DIVERGENTE",
          'color': Colors.yellow,
        };
      case "RF":
        return {
          'status': "RECONTAGEM FINALIZADA OK",
          'color': Colors.green,
        };
      case "Z":
        return {
          'status': "AGUARDANDO FINALIZAÇÃO",
          'color': Colors.orange,
        };
      default:
        return {
          'status': "STATUS DESCONHECIDO",
          'color': Colors.black,
        };
    }
  }

  static Color mapOrderListingStatusToColor(OrderListing order) {
    // switch (status) {
    //   case 'N':
    //     return const Color.fromARGB(255, 7, 142, 252);
    //   case 'C':
    //     return Theme.of(context).colorScheme.primary;
    //   case 'L':
    //     return MaterialTheme.lime500.value;
    //   default:
    //     return Theme.of(context).colorScheme.onSurface;
    // }

    if (order.isConfirmedBySystem) {
      return Colors.green;
    }

    if ((order.clearancesLength ?? 0) > 0) {
      return Colors.red;
    }

    if (order.isInProgress) {
      return const Color.fromARGB(255, 7, 142, 252);
    }

    if (order.isApproved) {
      return const Color.fromARGB(255, 146, 9, 192);
    }

    return const Color.fromARGB(255, 7, 142, 252);
  }

  static bool isOrder(num? operationType) => (operationType ?? 0) >= 1000;

  static bool canDeleteOrder(
      {required num? operationType, required bool confirmed}) {
    if (operationType == null) {
      return false;
    }

    if (isOrder(operationType) && confirmed) {
      return true;
    }

    if (getIt<MenuCubit>().user?.profile?.isB2B ?? false) {
      return false;
    }

    final List<num> allowedBudgetOperations = [900, 901, 903];

    return allowedBudgetOperations.contains(operationType);
  }

  static String getCurrentUrlPath(BuildContext? context) {
    final GoRouter router =
        context != null ? GoRouter.of(context) : getIt<GoRouter>();
    final RouteMatch lastMatch =
        router.routerDelegate.currentConfiguration.last;
    final RouteMatchList matchList = lastMatch is ImperativeRouteMatch
        ? lastMatch.matches
        : router.routerDelegate.currentConfiguration;
    return matchList.uri.toString();
  }

  static List<String> getPreviousUrlPaths(BuildContext context) {
    final GoRouter router = GoRouter.of(context);
    final RouteMatch lastMatch =
        router.routerDelegate.currentConfiguration.last;
    final RouteMatchList matchList = lastMatch is ImperativeRouteMatch
        ? lastMatch.matches
        : router.routerDelegate.currentConfiguration;
    final List<String> paths = [];
    for (final RouteMatch match in matchList.matches) {
      paths.add(match.matchedLocation.toString());
    }
    return paths;
  }

  static String getPreviousUrlPath(BuildContext context) {
    final List<String> paths = getPreviousUrlPaths(context);
    return paths.length > 1 ? paths[paths.length - 2] : '';
  }

  static String getOrderListingStatusMessage(OrderListing order) {
    if (order.isConfirmedBySystem) {
      return 'Confirmado';
    }
    if ((order.clearancesLength ?? 0) > 0) {
      final String orderName = order.isOrder ? 'Pedido' : 'Orçamento';
      return order.clearancesLength == 1
          ? '$orderName Possui uma Liberação'
          : '$orderName Possui ${order.clearancesLength} Liberações';
    }

    if (order.isApproved) {
      return 'Aprovado';
    }

    return 'Não Confirmado';
  }

  static String mapFailureToMessage(Failure failure) {
    if (getIt.isRegistered<MenuCubit>()) {
      final isB2b = (getIt<MenuCubit>().user?.profile?.isB2B ?? false);

      if (failure is ServerFailure && !failure.show) {
        if (isB2b) {
          return "Nossa equipe já foi alertada sobre esse erro e em breve ele será resolvido.\n\n${(failure.traceId != null && failure.traceId!.isNotEmpty) ? 'Protocolo: ${failure.traceId}' : ''} ";
        }
      }
    }

    switch (failure.runtimeType) {
      case ServerFailure:
        return (failure as ServerFailure).message;
      case CacheFailure:
        return (failure as CacheFailure).message;
      case UnexpectedFailure:
        return (failure as UnexpectedFailure).message ?? 'Erro desconhecido';
      case InvalidCustomerForSellerIdFailure:
        return (failure as InvalidCustomerForSellerIdFailure).message;
      case CustomerNotFoundFailure:
        return (failure as CustomerNotFoundFailure).message;
      default:
        return 'Erro desconhecido';
    }
  }

  static String mapFailureToTitle(Failure failure) {
    if (getIt.isRegistered<MenuCubit>()) {
      final isB2b = (getIt<MenuCubit>().user?.profile?.isB2B ?? false);
      if (failure is ServerFailure && !failure.show) {
        if (isB2b) {
          return 'Ops, ocorreu um problema!';
        }
      }
    }

    switch (failure.runtimeType) {
      case ServerFailure:
        return (failure as ServerFailure).title;
      case CacheFailure:
        return (failure as CacheFailure).title;
      case UnexpectedFailure:
        return (failure as UnexpectedFailure).title;
      case InvalidCustomerForSellerIdFailure:
        return (failure as InvalidCustomerForSellerIdFailure).title;
      case CustomerNotFoundFailure:
        return (failure as CustomerNotFoundFailure).title;
      default:
        return 'Erro desconhecido';
    }
  }

  static String mapSocketExceptionToMessage(SocketException exception) {
    switch (exception.osError?.errorCode) {
      case 7:
        return 'Erro de conexão';
      default:
        return 'Erro desconhecido';
    }
  }

  /// Handles unauthorized requests by refreshing the token and retrying the request.<br>
  /// This solution is not ideal, but it's the best we can do for now.
  static Future<Either<Failure, T>> handleUnauthorized<T>(
      Future<Either<Failure, T>> Function() apiCall) async {
    Either<Failure, T> result = await apiCall();

    return result.fold((failure) async {
      if (failure is ServerFailure && failure.statusCode == 401) {
        log('Handling unauthorized request for $apiCall');
        await Future.delayed(const Duration(milliseconds: 500));
        return await handleUnauthorized(apiCall);
      } else {
        return left(failure);
      }
    }, (r) => right(r));
  }

  static IconData mapNegotiationToIcon(num negotiationId) {
    switch (negotiationId) {
      case 1:
        return Icons.check_rounded;
      case 2:
        return Icons.today_rounded;
      case 3:
        return Icons.check_rounded;
      case 6:
        return Icons.account_balance_rounded;
      case 7:
        return Icons.credit_card_rounded;
      case 8:
        return Icons.credit_card_rounded;
      default:
        return Icons.credit_card_rounded;
    }
  }

  static String encodeBase64({required String value}) {
    final bytes = utf8.encode(value);
    final passCode = base64.encode(bytes);

    return passCode;
  }

  static Widget refreshButton(BuildContext context, Function onTap) {
    return BaseButton(
      expands: false,
      filled: false,
      borderRadius: 14,
      onPressed: () async {
        await onTap.call();
      },
      color: Theme.of(context).colorScheme.primary,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.refresh_outlined,
            color: Theme.of(context).colorScheme.primary,
          ),
          const Gap(8),
          Text(
            'Recarregar',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 20,
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
        ],
      ),
    );
  }

  static String sanitizeDocument(String document) {
    return document
        .trim()
        .replaceAll('.', '')
        .replaceAll('-', '')
        .replaceAll('/', '');
  }

  static String sanitizePhone(String phone) {
    return phone
        .trim()
        .replaceAll('(', '')
        .replaceAll(')', '')
        .replaceAll('-', '')
        .replaceAll(' ', '');
  }

  static String sanitizePostalCode(String postalCode) {
    return postalCode.trim().replaceAll('-', '').replaceAll('.', '');
  }

  static String maskDocument(String? document) {
    if (document == null) {
      return '';
    }

    if (document.length == 11 && UtilBrasilFields.isCPFValido(document)) {
      return UtilBrasilFields.obterCpf(document);
    } else if (document.length == 14 &&
        UtilBrasilFields.isCNPJValido(document)) {
      return UtilBrasilFields.obterCnpj(document);
    } else {
      return document;
    }
  }

  static bool isNumeric(String? s) {
    if (s == null) {
      return false;
    }
    return double.tryParse(s) != null;
  }

  static String mapSortTypeToString(SortType? sortType) {
    switch (sortType) {
      case SortType.asc:
        return 'A-Z';
      case SortType.desc:
        return 'Z-A';
      default:
        return '';
    }
  }

  static IconData mapSortTypeToIcon(SortType? sortType) {
    switch (sortType) {
      case SortType.asc:
        return Icons.arrow_downward_rounded;
      case SortType.desc:
        return Icons.arrow_upward_rounded;
      default:
        return Icons.arrow_downward_rounded;
    }
  }

  static String dateTimeToString(DateTime? dateTime, {bool withTime = false}) {
    if (dateTime == null) {
      return '';
    }

    final day = dateTime.day.toString().length > 1
        ? dateTime.day.toString()
        : '0${dateTime.day}';
    final month = dateTime.month.toString().length > 1
        ? dateTime.month.toString()
        : '0${dateTime.month}';

    if (withTime) {
      final hour = dateTime.hour.toString().length > 1
          ? dateTime.hour.toString()
          : '0${dateTime.hour}';
      final minute = dateTime.minute.toString().length > 1
          ? dateTime.minute.toString()
          : '0${dateTime.minute}';
      return '$day/$month/${dateTime.year} $hour:$minute';
    }
    return '$day/$month/${dateTime.year}';
  }

  static DateTime stringToDateTime(String dateTime, {bool withTime = false}) {
    final parts = dateTime.split(' ');
    if (!parts[0].contains('/')) {
      parts[0] =
          '${parts[0].substring(0, 2)}/${parts[0].substring(2, 4)}/${parts[0].substring(4)}';
    }
    final dateParts = parts[0].split('/');

    if (withTime) {
      if (parts.length > 1) {
        final timeParts = parts[1].split(':');
        return DateTime(
          int.parse(dateParts[2]),
          int.parse(dateParts[1]),
          int.parse(dateParts[0]),
          int.parse(timeParts[0]),
          int.parse(timeParts[1]),
        );
      }
    } else {
      return DateTime(
        int.parse(dateParts[2]),
        int.parse(dateParts[1]),
        int.parse(dateParts[0]),
      );
    }

    return DateTime(int.parse(dateParts[2]), int.parse(dateParts[1]),
        int.parse(dateParts[0]));
  }

  static String? getEnvironmentName({bool showPrefix = false}) {
    late String? environment;

    switch (Helpers.getFlavor()?.name) {
      case 'staging':
        environment = 'Homologação';
        break;
      case 'development':
        environment = 'Desenvolvimento';
        break;
      default:
        environment = null;
    }

    if (environment == null) {
      return null;
    }

    if (showPrefix) {
      return 'Ambiente: $environment';
    }

    return environment;
  }

  static int getGridCrossAxisCount(BuildContext context,
      {int minCount = 5, bool maxValue = false, int? maxCount}) {
    final currentCount = (MediaQuery.sizeOf(context).width ~/ 250).toInt();

    if (maxValue) {
      return max(currentCount, maxCount ?? minCount);
    }

    return min(currentCount, minCount);
  }

  static AppRoute getCurrentPlatformRoute(AppRoute route) {
    final MediaQueryData data = MediaQueryData.fromView(
        WidgetsBinding.instance.platformDispatcher.views.single);
    if (kIsWeb) {
      if (route.name == AppRoutes.productSearch.name) {
        return AppRoutes.webProductSearch;
      }

      if (route.name == AppRoutes.productDetails.name) {
        return AppRoutes.webProductDetails;
      }

      if (route.name == AppRoutes.productImageDetails.name &&
          data.size.width > 600) {
        return AppRoutes.webProductImageDetails;
      }

      if (route.name == AppRoutes.orderWallet.name) {
        return AppRoutes.webOrderWallet;
      }

      if (route.name == AppRoutes.signUp.name) {
        return AppRoutes.webSignUp;
      }

      if (route.name == AppRoutes.password.name) {
        return AppRoutes.webPassword;
      }

      if (route.name == AppRoutes.profile.name) {
        return AppRoutes.profileWeb;
      }

      if (route.name == AppRoutes.accountExclusion.name) {
        return AppRoutes.accountExclusionWeb;
      }
    }

    return route;
  }

  static double getSearchBarWidth(BuildContext context) {
    double maxWidth;
    final size = MediaQuery.sizeOf(context);
    switch (size.width) {
      case > 1220:
        maxWidth = 540;
        break;
      case > 1040:
        maxWidth = 400;
        break;
      case > 840:
        maxWidth = 300;
        break;
      default:
        maxWidth = 300;
    }

    return maxWidth;
  }

  /// `TEST_MODE=true` no `--dart-define` (dev local / homolog).
  static bool get testMode =>
      const bool.fromEnvironment('TEST_MODE', defaultValue: false);

  static bool get showDevLoginShortcut => testMode;

  static AppFlavor? getFlavor() {
    if (getIt<EnvironmentConfig>().appFlavor.isNotEmpty) {
      switch (getIt<EnvironmentConfig>().appFlavor) {
        case 'development':
          return AppFlavor.development;
        case 'staging':
          return AppFlavor.staging;
        default:
          return null;
      }
    }

    if (appFlavor != null) {
      switch (appFlavor) {
        case 'development':
          return AppFlavor.development;
        case 'staging':
          return AppFlavor.staging;
        default:
          return null;
      }
    }

    return null;
  }

  static Future<DateTimeRange?> showDateRangePickerDialog(
    BuildContext context, {
    DateTimeRange? dateRange,
    required Function(DateTimeRange dateRange) onConfirm,
  }) async {
    final result = await showDateRangePicker(
      context: context,
      initialDateRange: dateRange,
      firstDate: DateTime(2010),
      lastDate: DateTime.now(),
      locale: const Locale('pt', 'BR'),
      builder: (BuildContext context, Widget? child) {
        if (MaterialTheme.getScreenSize(context) == ScreenSize.compact) {
          return Dialog.fullscreen(
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 0.3,
              height: MediaQuery.of(context).size.height * 0.6,
              child: Container(
                padding: const EdgeInsets.all(16),
                child: Theme(
                  data: ThemeData.light().copyWith(
                    scaffoldBackgroundColor:
                        Theme.of(context).colorScheme.surface,
                    colorScheme: ColorScheme.light(
                      primary: Theme.of(context).colorScheme.primary,
                      secondary: const Color.fromARGB(62, 255, 153, 0),
                    ),
                  ),
                  child: child!,
                ),
              ),
            ),
          );
        }

        return Dialog(
          child: SizedBox(
            width: MediaQuery.of(context).size.width * 0.3,
            height: MediaQuery.of(context).size.height * 0.6,
            child: Container(
              padding: const EdgeInsets.all(16),
              child: Theme(
                data: ThemeData.light().copyWith(
                  scaffoldBackgroundColor:
                      Theme.of(context).colorScheme.surface,
                  colorScheme: ColorScheme.light(
                    primary: Theme.of(context).colorScheme.primary,
                    secondary: const Color.fromARGB(62, 255, 153, 0),
                  ),
                ),
                child: child!,
              ),
            ),
          ),
        );
      },
    );

    if (result != null) {
      onConfirm(result);
    } else {
      return null;
    }
    return null;
  }

  static String insufficientStorageMessage(ProductListing product) {
    if (product.stock == 0) {
      return 'Não há estoque para este produto.';
    }

    if (product.storages.isEmpty && product.stock > 0) {
      return 'A filial: ${getIt<SearchResultCubit>().company?.shortName} não possui estoque para este produto. \nPorém, o produto possui estoque em outras filiais.';
    }

    return 'A filial: ${getIt<SearchResultCubit>().company?.shortName} não possui estoque para este produto.';
  }

  static Widget? searchBarLeading(
    ProductSearchType type,
    BuildContext context, {
    required bool enabled,
  }) {
    if (!enabled) {
      return null;
    }
    if (!MaterialTheme.isCompactScreen(context)) {
      switch (type) {
        case ProductSearchType.licensePlate:
          return Text(
            'Placa: ',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
          );
        case ProductSearchType.vehicle:
          return Text(
            'Veículo: ',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
          );
        default:
          return null;
      }
    } else {
      switch (type) {
        case ProductSearchType.licensePlate:
          return Text(
            'Placa: ',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
          );
        case ProductSearchType.vehicle:
          return Text(
            'Veículo: ',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
          );
        default:
          return Hero(
            tag: 'search',
            child: Icon(
              Icons.search,
              color: Theme.of(context).colorScheme.secondaryContainer,
            ),
          );
      }
    }
  }

  static sharePdf({
    required DataPdf dataPdf,
    String? fileName,
  }) {
    if (!kIsWeb) {
      if (dataPdf.file.$1 != null) {
        OpenFilex.open(dataPdf.file.$1!);
      }
    } else {
      final blob = html.Blob([dataPdf.file.$2], 'application/pdf');
      final urlBlob = html.Url.createObjectUrlFromBlob(blob);

      html.AnchorElement(href: urlBlob)
        ..setAttribute(
          "download",
          fileName.toString(),
        )
        ..click();

      html.Url.revokeObjectUrl(urlBlob);
    }
  }

  static Widget mapNegotiationToPaymentIcon(num negotiationId) {
    switch (negotiationId) {
      case 128:
        return Image.asset('packages/checkout/assets/images/pix.png');
      case 526 || 525:
        return const Icon(
          Icons.credit_card_rounded,
        );
      // return Image.asset('packages/checkout/assets/images/fixpay-icon.png');
      default:
        return Image.asset(
          'packages/checkout/assets/images/boleto-icon.png',
          color: Colors.black,
        );
    }
  }
}

extension StringCasingExtension on String {
  String toCapitalized() =>
      length > 0 ? '${this[0].toUpperCase()}${substring(1).toLowerCase()}' : '';
  String toTitleCase() => replaceAll(RegExp(' +'), ' ')
      .split(' ')
      .map((str) => str.toCapitalized())
      .join(' ');
}

extension TruncateDoubles on double {
  double truncateToDecimalPlaces(int fractionalDigits) =>
      (this * pow(10, fractionalDigits)).truncate() / pow(10, fractionalDigits);
}

class HexColor extends Color {
  static int _getColorFromHex(String hexColor) {
    hexColor = hexColor.toUpperCase().replaceAll("#", "");
    if (hexColor.length == 6) {
      hexColor = "FF$hexColor";
    }
    return int.parse(hexColor, radix: 16);
  }

  HexColor(final String hexColor) : super(_getColorFromHex(hexColor));
}

/// Folga inferior para FAB acima da navbar flutuante do vendedor (rotas avulsas).
double sellerNavFabBottomInset(BuildContext context) =>
    SellerShellInsets.of(context).chromeHeight(hasFab: true) -
    MediaQuery.paddingOf(context).bottom;

/// Métricas do chrome inferior do shell do vendedor (navbar + FAB).
class SellerShellInsets {
  SellerShellInsets._(this.safeBottom);

  final double safeBottom;

  static const double navOuterBottom = 12;
  static const double navInnerVertical = 10;
  static const double iconSlot = 44;
  static const double labelGap = 2;
  static const double labelHeight = 12;
  static const double fabGap = 12;
  static const double standardFabHeight = 56;
  static const double extendedFabHeight = 56;
  static const double contentBreathing = 16;

  static SellerShellInsets of(BuildContext context) =>
      SellerShellInsets._(MediaQuery.paddingOf(context).bottom);

  double get navBarHeight =>
      navInnerVertical * 2 + iconSlot + labelGap + labelHeight;

  double chromeHeight({required bool hasFab, bool extendedFab = false}) {
    var height = navOuterBottom + safeBottom + navBarHeight;
    if (hasFab) {
      height += fabGap +
          (extendedFab ? extendedFabHeight : standardFabHeight);
    }
    return height;
  }

  double contentBottomPadding({required bool hasFab, bool extendedFab = false}) =>
      chromeHeight(hasFab: hasFab, extendedFab: extendedFab) + contentBreathing;
}
