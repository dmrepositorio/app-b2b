// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:app_jspecas/modules/product/domain/entities/product.dart';
import 'package:app_jspecas/modules/product/presentation/widgets/product_card/product_card.dart';

class HomeProductList extends StatelessWidget {
  final List<Product> products;

  const HomeProductList({
    super.key,
    required this.products,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 250,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: products.length,
        shrinkWrap: true,
        itemBuilder: (context, index) {
          final product = products[index];
          return ProductCard(
            type: ProductCardType.vertical,
            product: product,
          );
        },
        separatorBuilder: (context, index) {
          return const SizedBox(width: 20);
        },
      ),
    );
  }
}
