import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/webview/presentation/bloc/web_view_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class WebviewProviders {
  static final all = [
    BlocProvider<WebViewCubit>(
      create: (context) => getIt(),
    ),
  ];
}
