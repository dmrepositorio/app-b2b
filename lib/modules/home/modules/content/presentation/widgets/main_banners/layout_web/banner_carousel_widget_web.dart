import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:jslabs_theme/widgets/primitives/base_shimmer.dart';
import 'package:app_jspecas/core/redirection/content_redirection.dart';
import 'package:app_jspecas/modules/company/domain/entities/company.dart';
import 'package:app_jspecas/modules/company/domain/usecases/retrieve_company.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:contentful_api/core/enum/banner_size.dart';
import 'package:contentful_api/core/enum/destination.dart';
import 'package:contentful_api/core/model/redirect_model.dart';
import 'package:contentful_api/modules/content/data/models/banner_model.dart';
import 'package:flutter/material.dart';

class BannerCarouselWidgetWeb extends StatelessWidget {
  final BannerModel banner;
  final BannerSizeWeb? bannerSize;
  final bool borderRadius;
  final Widget? extraInfos;
  final BaseShimmer? customShimmer;
  final Decoration? boxDecoration;
  final double? margin;
  final BoxFit? fit;

  const BannerCarouselWidgetWeb({
    super.key,
    required this.banner,
    this.borderRadius = false,
    this.extraInfos,
    this.customShimmer,
    this.boxDecoration,
    this.margin,
    this.bannerSize,
    this.fit,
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
                  child: _handleImageBanner(),
                ),
                if (extraInfos != null) extraInfos!,
              ],
            )
          : _handleImageBanner(),
    );
  }

  Widget _handleImageBanner() {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: Container(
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
          child: CachedNetworkImage(
            imageUrl: banner.imageUrl ?? '',
            height: bannerSize?.imgHeight,
            width: bannerSize?.imgWidth,
            placeholder: (context, url) =>
                customShimmer ??
                BaseShimmer(borderRadius: borderRadius ? 16 : 0),
            fit: fit ?? BoxFit.cover,
          ),
        ),
      ),
    );
  }
}
