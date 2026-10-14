import 'package:flutter/material.dart';

// Package imports:
import 'package:cached_network_image/cached_network_image.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';

// Project imports:
import 'package:jslabs_theme/themes/theme.dart';
import 'package:app_jspecas/modules/product/domain/entities/product.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_details/product_details_image_carousel.dart';

class ProductImageDetailsPage extends StatefulWidget {
  final Product product;
  final int imageIndex;
  final bool isModal;

  const ProductImageDetailsPage({
    super.key,
    required this.product,
    required this.imageIndex,
    this.isModal = false,
  });

  static Future<void> show({
    required BuildContext context,
    required Product product,
    required int imageIndex,
  }) async {
    await showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.image_search_rounded,
                      color: Theme.of(context).colorScheme.primary,
                      size: 28,
                    ),
                    const Gap(8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${product.name}',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge!
                                .copyWith(
                                  fontWeight: FontWeight.w600,
                                  color:
                                      Theme.of(context).colorScheme.onSurface,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    )
                  ],
                ),
                const Gap(16),
                Expanded(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.sizeOf(context).width * 0.9,
                      maxHeight: MediaQuery.sizeOf(context).height * 0.9,
                    ),
                    child: ProductImageDetailsPage(
                      product: product,
                      imageIndex: imageIndex,
                      isModal: true,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  State<ProductImageDetailsPage> createState() =>
      _ProductImageDetailsPageState();
}

class _ProductImageDetailsPageState extends State<ProductImageDetailsPage> {
  late int _imageIndex;
  late int _length;

  @override
  void initState() {
    _imageIndex = widget.imageIndex;
    _length = widget.product.images!.length;

    super.initState();
  }

  void _onPageChanged(int index) {
    setState(() {
      _imageIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Stack(
        children: [
          PhotoViewGallery.builder(
            itemCount: _length,
            pageController: PageController(
              initialPage: _imageIndex,
            ),
            onPageChanged: _onPageChanged,
            builder: (context, index) {
              return PhotoViewGalleryPageOptions(
                minScale: PhotoViewComputedScale.contained,
                imageProvider: CachedNetworkImageProvider(
                  widget.product.images![_imageIndex].url!,
                ),
                heroAttributes: !widget.isModal
                    ? PhotoViewHeroAttributes(
                        tag: widget.product.images![_imageIndex].url!,
                      )
                    : null,
              );
            },
            backgroundDecoration: BoxDecoration(
              color: widget.isModal
                  ? Theme.of(context).colorScheme.surface
                  : Theme.of(context).colorScheme.surfaceDim,
            ),
          ),
          if (MaterialTheme.getScreenSize(context) != ScreenSize.compact) ...[
            Positioned(
              top: MediaQuery.sizeOf(context).height * 0.9 / 2 - 86,
              bottom: MediaQuery.sizeOf(context).height * 0.9 / 2 - 52,
              right: 36,
              child: Theme(
                data: ThemeData(
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  splashFactory: NoSplash.splashFactory,
                ),
                child: IconButton(
                  onPressed: () {
                    _onPageChanged((_imageIndex + 1) % _length);
                  },
                  icon: Icon(
                    Icons.chevron_right_rounded,
                    color: Theme.of(context).colorScheme.primary,
                    size: 72,
                  ),
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            Positioned(
              top: MediaQuery.sizeOf(context).height * 0.9 / 2 - 86,
              bottom: MediaQuery.sizeOf(context).height * 0.9 / 2 - 52,
              left: 36,
              child: IconButton(
                onPressed: () {
                  _onPageChanged((_imageIndex - 1) % _length);
                },
                icon: Icon(
                  Icons.chevron_left_rounded,
                  color: Theme.of(context).colorScheme.primary,
                  size: 72,
                ),
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Row(
              children: [
                if (!widget.isModal)
                  IconButton(
                    onPressed: () {
                      GoRouter.of(context).pop();
                    },
                    icon: Icon(
                      Icons.arrow_back_rounded,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                const Spacer(),
                Text(
                  '${_imageIndex + 1}/$_length',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 18,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                )
              ],
            ),
          ),
          Positioned(
            bottom: 24,
            left: 16,
            right: 16,
            child: ImageCarouselIndicator(
              itemIndex: _imageIndex,
              length: _length,
            ),
          ),
        ],
      ),
    );
  }
}
