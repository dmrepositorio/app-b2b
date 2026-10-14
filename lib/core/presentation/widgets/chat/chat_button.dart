import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/config/environment_config.dart';
import 'package:app_jspecas/core/presentation/widgets/chat/chat_dialog.dart';
import 'package:app_jspecas/core/routes/app_routes.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/menu/presentation/bloc/menu_cubit.dart';
import 'package:floating_draggable_widget/floating_draggable_widget.dart';
import 'package:flutter/material.dart';

class ChatButton extends StatelessWidget {
  final Widget child;
  final String url;
  ChatButton({super.key, required this.child})
      : url = getIt<EnvironmentConfig>()
            .apiBaseUrl
            .replaceFirst(RegExp(r'/api'), '/chat');

  bool _isShowInSignIn(BuildContext context) => [
        AppRoutes.signIn.path,
        AppRoutes.signIn.webPath,
        AppRoutes.signUp.path,
        AppRoutes.signUp.webPath,
        AppRoutes.webSignUp.path,
        AppRoutes.webSignUp.webPath,
        AppRoutes.webPassword.path,
        AppRoutes.webPassword.webPath,
        AppRoutes.password.path,
        AppRoutes.password.webPath
      ].contains(
        Helpers.getCurrentUrlPath(context),
      );

  @override
  Widget build(BuildContext context) {
    if (getIt<MenuCubit>().user?.profile?.isB2B ??
        false || _isShowInSignIn(context)) {
      if (MaterialTheme.getScreenSize(context) != ScreenSize.compact) {
        return FloatingDraggableWidget(
          floatingWidgetWidth: 168,
          floatingWidgetHeight: 64,
          dy: MediaQuery.of(context).size.height * 0.8,
          dx: MediaQuery.of(context).size.width * 0.88,
          autoAlign: true,
          floatingWidget: Padding(
            padding: const EdgeInsets.all(8.0),
            child: FloatingActionButton(
              backgroundColor: Theme.of(context).colorScheme.primary,
              onPressed: () => ChatDialog.show(context),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Theme.of(context).colorScheme.surface,
                    ),
                    child: Center(
                      child: Image.asset(
                        'assets/images/little_jota_chat.png',
                        width: 40,
                      ),
                    ),
                  ),
                  const SizedBox(
                    width: 5,
                  ),
                  Text(
                    "Fale com a gente",
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.surface,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
          mainScreenWidget: child,
        );
      }

      if (Helpers.getCurrentUrlPath(context) == AppRoutes.home.path ||
          _isShowInSignIn(context)) {
        return FloatingDraggableWidget(
          floatingWidgetWidth: 80,
          floatingWidgetHeight: 80,
          dy: MediaQuery.of(context).size.height * 0.8,
          dx: MediaQuery.of(context).size.width * 0.78,
          autoAlign: true,
          floatingWidget: Padding(
            padding: const EdgeInsets.all(8.0),
            child: FloatingActionButton(
              backgroundColor: Theme.of(context).colorScheme.primary,
              onPressed: () => ChatDialog.show(context),
              child: const Icon(
                size: 40,
                Icons.chat_rounded,
              ),
            ),
          ),
          mainScreenWidget: child,
        );
      }
    }
    return child;
  }
}
