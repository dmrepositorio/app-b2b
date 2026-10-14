import 'package:app_jspecas/modules/webview/presentation/bloc/web_view_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:go_router/go_router.dart';

class WebViewCubit extends Cubit<WebViewState> {
  WebViewCubit() : super(WebViewInitial());
  InAppWebViewController? webViewController;

  double progressChanged(double progress) {
    emit(WebViewLoading(progress: progress));
    if (!(progress < 1.0)) {
      emit(WebViewInitial());
    }

    return progress;
  }

  Future<NavigationActionPolicy> shouldOverrideUrlLoading(
      InAppWebViewController controller,
      NavigationAction shouldOverrideUrlLoadingRequest) async {
    var uri = shouldOverrideUrlLoadingRequest.request.url;
    if (uri == null) {
      return NavigationActionPolicy.CANCEL;
    }
    final uriString = uri.toString();
    if (uriString.startsWith('http://') || uriString.startsWith('https://')) {
      return NavigationActionPolicy.ALLOW;
    } else {
      return NavigationActionPolicy.CANCEL;
    }
  }

  Future<bool?> onCreateWindow(
      InAppWebViewController controller, CreateWindowAction action) async {
    var uri = action.request.url;
    if (uri == null) {
      return false;
    }
    final uriString = uri.toString();
    if (uriString.startsWith('http://') || uriString.startsWith('https://')) {
      return true;
    } else {
      return false;
    }
  }

  Future<void> canPop(BuildContext context) async {
    if (await webViewController?.canGoBack() ?? false) {
      webViewController?.goBack();
    } else {
      if (context.mounted) {
        if (context.canPop()) {
          context.pop();
        }
      }
    }
  }
}
