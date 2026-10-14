import 'package:checkout/connect_checkout.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DependencyInjectionCheckout {
  static Future<void> inject({required ConnectCheckout connectCheckout}) async {}

  static List<BlocProvider> getCheckoutBlocProviders() => [];
}
