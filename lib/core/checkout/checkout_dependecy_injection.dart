import 'dart:developer';

import 'package:app_jspecas/app.dart';
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/config/environment_config.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:checkout/connect_checkout.dart';
import 'package:checkout/dependency_injection.dart' as dp_pack;
import 'package:flutter_bloc/flutter_bloc.dart';

class CheckoutDependecyInjection {
  Future<void> startCheckoutPackage() async {
    final envConfig = getIt<EnvironmentConfig>();

    log(
      'Package checkout connect in ${Helpers.getFlavor()?.name} flag is ${Helpers.getFlavor()?.name == AppFlavor.staging.name}',
    );

    final connectCheckout = ConnectCheckout(
      url: envConfig.apiBaseUrl,
      apiKey: envConfig.apiKey,
      itsDevelopment: Helpers.getFlavor()?.name == AppFlavor.staging.name,
    );

    await dp_pack.DependencyInjectionCheckout.inject(
      connectCheckout: connectCheckout,
    );
  }

  static List<BlocProvider> getProvidersCheckout() {
    return dp_pack.DependencyInjectionCheckout.getCheckoutBlocProviders();
  }
}
