// Project imports:
import 'package:app_jspecas/core/checkout/checkout_dependecy_injection.dart';
import 'package:app_jspecas/core/core_dependecy_injection.dart';
import 'package:app_jspecas/core/firebase/firebase_dependency_injection.dart';
import 'package:app_jspecas/core/messenger/messenger_dependency_injection.dart';
import 'package:app_jspecas/core/sentry_log/sentry_logs_dependency_injection.dart';
import 'package:app_jspecas/modules/address/address_dependency_injection.dart';
import 'package:app_jspecas/modules/auth/auth_dependency_injection.dart';
import 'package:app_jspecas/modules/brand/brand_dependency_injection.dart';
import 'package:app_jspecas/modules/category/category_dependency_injection.dart';
import 'package:app_jspecas/modules/clearance/clearance_dependency_injection.dart';
import 'package:app_jspecas/modules/company/company_dependency_injection.dart';
import 'package:app_jspecas/modules/customer/customer_dependency_injection.dart';
import 'package:app_jspecas/modules/favorite/favorite_dependency_injection.dart';
import 'package:app_jspecas/modules/group/group_dependency_injection.dart';
import 'package:app_jspecas/modules/home/home_dependency_injection.dart';
import 'package:app_jspecas/modules/menu/menu_dependency_injection.dart';
import 'package:app_jspecas/modules/order/modules/negotiation/negotiation_dependency_injection.dart';
import 'package:app_jspecas/modules/order/modules/operation/operation_dependency_injection.dart';
import 'package:app_jspecas/modules/order/modules/origin/origin_dependency_injection.dart';
import 'package:app_jspecas/modules/order/modules/output_type/output_type_dependency_injection.dart';
import 'package:app_jspecas/modules/order/order_dependency_injection.dart';
import 'package:app_jspecas/modules/princing_table/pricing_table_dependency_injection.dart';
import 'package:app_jspecas/modules/product/product_dependency_injection.dart';
import 'package:app_jspecas/modules/region/region_dependency_injection.dart';
import 'package:app_jspecas/modules/seller/seller_dependency_injection.dart';
import 'package:app_jspecas/modules/shipping/shipping_dependency_injection.dart';
import 'package:app_jspecas/modules/vehicle/vehicle_dependency_injection.dart';
import 'package:app_jspecas/modules/webview/webview_dependency_injection.dart';
import 'package:app_jspecas/modules/user/user_dependency_injection.dart';

Future<void> injectDependecies() async {
  //* Core
  await FirebaseDependencyInjection().inject();
  await CoreDependencyInjection().inject();
  await SentryLogsDependencyInjection().inject();

  //* Modules
  await AuthDependencyInjection().inject();
  await UserDependencyInjection().inject();
  await PricingTableDependencyInjection().inject();
  await CustomerDependencyInjection().inject();
  await ShippingDependencyInjection().inject();
  await RegionDependencyInjection().inject();
  await ProductDependecyInjection().inject();
  await FavoriteDependencyInjection().inject();
  await OrderDependencyInjection().inject();
  await CompanyDependencyInjection().inject();
  await OperationDependencyInjection().inject();
  await OriginDependencyInjection().inject();
  await NegotiationDependencyInjection().inject();
  await OutputTypeDependencyInjection().inject();
  await ClearanceDependencyInjection().inject();
  await GroupDependencyInjection().inject();
  await CategoryDependencyInjection().inject();
  await BrandDependencyInjection().inject();
  await HomeDependencyInjection().inject();
  await MenuDependencyInjection().inject();
  await AddressDependencyInjection().inject();
  await WebViewDependencyInjection().inject();
  await MessengerDependencyInjection().inject();
  await VehicleDependencyInjection().inject();
  await SellerDependencyInjection().inject();

  //* External
  await CheckoutDependecyInjection().startCheckoutPackage();
}
