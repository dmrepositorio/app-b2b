import 'package:jslabs_theme/widgets/primitives/base_button.dart';
import 'package:app_jspecas/core/redirection/content_redirection.dart';
import 'package:contentful_api/core/model/redirect_model.dart';
import 'package:flutter/material.dart';

class ExtraInfoBannerWidgetWeb extends StatelessWidget {
  final String? title;
  final String? description;
  final String? titleButton;
  final RedirectModel? redirect;
  final double? width;

  const ExtraInfoBannerWidgetWeb({
    super.key,
    this.title,
    this.description,
    this.titleButton,
    this.redirect,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                title!,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 22,
                    ),
                textAlign: TextAlign.start,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          if (description != null)
            Text(
              description!,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 16,
                  ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          if (titleButton != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: BaseButton(
                filled: false,
                expands: false,
                borderRadius: 10,
                child: Text(
                  titleButton!,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontSize: 13,
                      color: Theme.of(context).colorScheme.primary),
                ),
                onPressed: () {
                  if (redirect != null) {
                    final redirectContent = ContentRedirectionImpl();
                    redirectContent.redirection(redirect!);
                  }
                },
              ),
            ),
        ],
      ),
    );
  }
}
