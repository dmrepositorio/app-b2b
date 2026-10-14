import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/config/environment_config.dart';

import 'package:jslabs_theme/widgets/dialog/base_modal_dialog.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/modules/webview/presentation/pages/generic_web_view_page.dart';
import 'package:flutter/material.dart';
import 'package:jslabs_theme/widgets/bottom_sheet/base_modal_bottom_sheet.dart';

class ChatDialog extends StatelessWidget {
  final String url;
  ChatDialog({super.key})
      : url = getIt<EnvironmentConfig>()
            .apiBaseUrl
            .replaceFirst(RegExp(r'(?<=https?://[^/]+)/api'), '/chat');

  static Future<void> show(BuildContext context) async {
    if (MaterialTheme.getScreenSize(context) != ScreenSize.compact) {
      await showDialog(
        context: context,
        builder: (context) {
          return ChatDialog();
        },
      );
      return;
    }

    await showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        return ChatDialog();
      },
    );
  }

  Widget _content(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.75,
      ),
      child: GenericWebViewPage(
        urlDestination: url,
        showTopBar: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (MaterialTheme.getScreenSize(context) != ScreenSize.compact) {
      return BaseModalDialog(
        closeButton: true,
        title: "Assistente virtual",
        icon: Icons.chat,
        child: _content(context),
      );
    }
    return BaseModalBottomSheet(
      title: "Assistente virtual",
      icon: Icons.chat,
      child: _content(context),
    );
  }
}
