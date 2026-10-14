// Flutter imports:
import 'package:app_jspecas/modules/product/presentation/pages/product_image_details_page.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:gap/gap.dart';

// Project imports:
import 'package:jslabs_theme/widgets/primitives/base_image_display.dart';
import 'package:app_jspecas/modules/product/domain/entities/product.dart';
import 'package:app_jspecas/modules/product/domain/entities/product_image.dart';

class ProductDetailsDesktopImagePreview extends StatefulWidget {
  final Product product;

  const ProductDetailsDesktopImagePreview({
    super.key,
    required this.product,
  });

  @override
  State<ProductDetailsDesktopImagePreview> createState() =>
      _ProductDetailsDesktopImagePreviewState();
}

class _ProductDetailsDesktopImagePreviewState
    extends State<ProductDetailsDesktopImagePreview> {
  ProductImage? _selectedImage;

  ProductImage? get selectedImage => widget.product.images == null
      ? null
      : _selectedImage ?? widget.product.images?.first;

  @override
  Widget build(BuildContext context) {
    if (widget.product.images == null || widget.product.images!.isEmpty) {
      return SizedBox(
        height: 450,
        width: 100,
        child: Center(
          child: Text(
            'Sem imagens disponíveis',
            style: TextStyle(
              color: Theme.of(context).colorScheme.secondaryContainer,
              fontSize: 18,
            ),
          ),
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.product.images != null && widget.product.images!.isNotEmpty)
          SizedBox(
            height: 450,
            width: 100,
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context).copyWith(
                scrollbars: false,
              ),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: widget.product.images?.length ?? 0,
                scrollDirection: Axis.vertical,
                itemBuilder: (context, index) {
                  final image = widget.product.images?[index];
                  return InkWell(
                    onTap: () {
                      setState(() {
                        _selectedImage = image;
                      });
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selectedImage == image
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.outline,
                        ),
                      ),
                      child: IgnorePointer(
                        child: BaseImageDisplay(
                          imagePreview: false,
                          imageUrl: image?.url,
                          height: 100,
                          width: 100,
                        ),
                      ),
                    ),
                  );
                },
                separatorBuilder: (context, index) => const Gap(16),
              ),
            ),
          ),
        const Gap(16),
        Expanded(
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline,
                ),
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: child,
                  );
                },
                child: BaseImageDisplay(
                  key: ValueKey(selectedImage?.url ?? 'no_image'),
                  imageUrls: widget.product.images?.map((e) => e.url!).toList(),
                  imageUrl:
                      widget.product.images == null ? null : selectedImage?.url,
                  imageIndex: selectedImage != null
                      ? widget.product.images?.indexOf(selectedImage!)
                      : 0,
                  height: 450,
                  width: double.infinity,
                  onTap: () async {
                    await ProductImageDetailsPage.show(
                      context: context,
                      product: widget.product,
                      imageIndex:
                          widget.product.images?.indexOf(selectedImage!) ?? 0,
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
