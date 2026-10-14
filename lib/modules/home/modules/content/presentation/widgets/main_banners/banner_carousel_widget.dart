import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:jslabs_theme/widgets/primitives/base_shimmer.dart';
import 'package:app_jspecas/core/redirection/content_redirection.dart';
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/modules/company/domain/entities/company.dart';
import 'package:app_jspecas/modules/company/domain/usecases/retrieve_company.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:contentful_api/core/enum/banner_size.dart';
import 'package:contentful_api/core/enum/destination.dart';
import 'package:contentful_api/core/model/redirect_model.dart';
import 'package:contentful_api/modules/content/data/models/banner_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class BannerCarouselWidget extends StatelessWidget {
  final BannerModel banner;
  final BannerSize? bannerSize;
  final bool borderRadius;
  final Widget? extraInfos;
  final BaseShimmer? customShimmer;
  final Decoration? boxDecoration;
  final double? margin;

  const BannerCarouselWidget({
    super.key,
    required this.banner,
    this.borderRadius = false,
    this.extraInfos,
    this.customShimmer,
    this.boxDecoration,
    this.margin,
    this.bannerSize,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        final redirect = ContentRedirectionImpl();
        if (banner.promotion != null) {
          if (banner.promotion?.filterByCompany ?? false) {
            RetrieveCompany retrieveCompany = getIt<RetrieveCompany>();

            Company? company =
                retrieveCompany(NoParams()).getOrElse(() => null);

            redirect.redirection(
              RedirectModel(
                destination: Destination.PROMOTION_BY_COMPANY,
                destinationValue: company?.id.toString(),
              ),
            );
          } else {
            String destination = '';

            for (final id in banner.promotion?.filterByIds ?? []) {
              destination += '$id/';
            }

            destination = destination.substring(0, destination.length - 1);

            redirect.redirection(
              RedirectModel(
                destination: Destination.PROMOTION,
                destinationValue: destination,
              ),
            );
          }
        } else {
          redirect.redirection(
            RedirectModel(
              destination: banner.destination,
              destinationValue: banner.destinationValue,
            ),
          );
        }
      },
      child: extraInfos != null
          ? Column(
              children: [
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 6.0),
                  child: _handleImageBanner(context),
                ),
                if (extraInfos != null) extraInfos!,
              ],
            )
          : _handleImageBanner(context),
    );
  }

  Widget _handleImageBanner(BuildContext context) {
    return Container(
      decoration: boxDecoration,
      margin: EdgeInsets.symmetric(horizontal: margin ?? 0),
      child: ClipRRect(
        borderRadius: borderRadius
            ? const BorderRadius.all(
                Radius.circular(16),
              )
            : const BorderRadius.all(
                Radius.circular(0),
              ),
        child: ((kIsWeb &&
                        MaterialTheme.getScreenSize(context) ==
                            ScreenSize.compact) ||
                    (MaterialTheme.getScreenSize(context) !=
                        ScreenSize.compact)) &&
                banner.imageAlternativeLayoutUrl != null &&
                banner.imageAlternativeLayoutUrl!.isNotEmpty
            ? CachedNetworkImage(
                imageUrl: banner.imageAlternativeLayoutUrl ?? '',
                height: bannerSize?.imgHeight,
                width: bannerSize?.imgWidth,
                placeholder: (context, url) =>
                    customShimmer ??
                    BaseShimmer(borderRadius: borderRadius ? 16 : 0),
                fit: BoxFit.cover,
              )
            : CachedNetworkImage(
                imageUrl: banner.imageUrl ?? '',
                height: bannerSize?.imgHeight,
                width: bannerSize?.imgWidth,
                placeholder: (context, url) =>
                    customShimmer ??
                    BaseShimmer(borderRadius: borderRadius ? 16 : 0),
                fit: BoxFit.cover,
              ),
      ),
    );
  }
}
