import 'package:jslabs_theme/widgets/primitives/base_shimmer.dart';
import 'package:app_jspecas/core/redirection/content_redirection.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:contentful_api/core/enum/destination.dart';
import 'package:contentful_api/core/model/redirect_model.dart';
import 'package:contentful_api/modules/content/data/models/category_item_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class CategoryItemWidgetWeb extends StatelessWidget {
  final CategoryItemModel categoryItem;
  const CategoryItemWidgetWeb({
    super.key,
    required this.categoryItem,
  });

  @override
  Widget build(BuildContext context) {
    final bool isSvgImg = categoryItem.urlImage?.contains('.svg') ?? false;

    return GestureDetector(
      onTap: () {
        final redirect = ContentRedirectionImpl();
        redirect.redirection(
          RedirectModel(
            destination: Destination.CATEGORY,
            destinationValue: categoryItem.idCategory,
          ),
        );
      },
      child: SizedBox(
        width: 70,
        child: Column(
          children: [
            Container(
              height: 70,
              width: 70,
              decoration: BoxDecoration(
                color: isSvgImg && categoryItem.backgroundColor != null
                    ? HexColor(categoryItem.backgroundColor!)
                    : Colors.transparent,
                borderRadius: const BorderRadius.all(
                  Radius.circular(20),
                ),
                border: Border.all(
                  color: HexColor(categoryItem.borderColor ?? ''),
                  width: 2,
                ),
              ),
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: Padding(
                  padding: const EdgeInsets.all(6.0),
                  child: isSvgImg
                      ? SvgPicture.network(
                          categoryItem.urlImage ?? '',
                          fit: BoxFit.fill,
                          colorFilter:
                              isSvgImg && categoryItem.iconColor != null
                                  ? ColorFilter.mode(
                                      HexColor(categoryItem.iconColor!),
                                      BlendMode.srcIn)
                                  : null,
                          placeholderBuilder: (context) => const BaseShimmer(
                            height: 80,
                            width: 80,
                            borderRadius: 20,
                          ),
                        )
                      : CachedNetworkImage(
                          imageUrl: categoryItem.urlImage ?? '',
                          placeholder: (context, url) => const BaseShimmer(
                            height: 80,
                            width: 80,
                            borderRadius: 20,
                          ),
                          fit: BoxFit.fill,
                        ),
                ),
              ),
            ),
            Expanded(
              child: Text(
                categoryItem.title.replaceAll(' ', '\n'),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.secondaryContainer,
                    ),
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
              ),
            )
          ],
        ),
      ),
    );
  }
}
