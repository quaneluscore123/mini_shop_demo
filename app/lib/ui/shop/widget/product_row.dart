import 'package:domain/domain.dart';
import 'package:flutter/material.dart';

import '../../../app.dart';
import 'product_card.dart';

class ProductRow extends StatelessWidget {
  const ProductRow({required this.products, super.key});

  static const columnCount = 2;

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: ProductCard.height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Dimens.d12.responsive(),
        children: [
          for (final product in products)
            Expanded(
              key: ValueKey(product.id),
              child: ProductCard(product: product),
            ),
          // Keeps the last product at its normal width.
          for (var i = products.length; i < columnCount; i++) const Spacer(),
        ],
      ),
    );
  }
}
