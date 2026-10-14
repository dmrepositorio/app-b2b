import 'package:jslabs_theme/widgets/primitives/base_button.dart';
import 'package:app_jspecas/core/redirection/content_redirection.dart';
import 'package:contentful_api/core/model/redirect_model.dart';
import 'package:flutter/material.dart';

class ExtraInfoBannerWidget extends StatelessWidget {
  final String? title;
  final String? description;
  final String? titleButton;
  final RedirectModel? redirect;

  const ExtraInfoBannerWidget({
    super.key,
    this.title,
    this.description,
    this.titleButton,
    this.redirect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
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
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
              textAlign: TextAlign.start,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        if (description != null)
          Padding(
            padding: const EdgeInsets.only(left: 8, right: 8),
            child: Text(
              description!,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                  ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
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
                      fontSize: 14,
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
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
    );
  }
}
