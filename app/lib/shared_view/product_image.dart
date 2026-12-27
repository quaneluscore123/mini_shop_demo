import 'package:cached_network_image/cached_network_image.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';

import '../app.dart';

/// The thumbnail of a product, or one of the bundled fruits when it can not be loaded.
class ProductImage extends StatelessWidget {
  const ProductImage({
    required this.product,
    required this.width,
    required this.height,
    super.key,
  });

  final Product product;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    const backgrounds = ShopColors.productBackgrounds;
    final fallbacks = [
      Assets.images.apple,
      Assets.images.kiwi,
      Assets.images.mango,
      Assets.images.strawberry,
    ];
    // The first product of the catalog has id 1.
    final index = (product.id - 1) % backgrounds.length;
    final fallback = fallbacks[index].image(height: height * 0.76);

    return ClipRRect(
      borderRadius: BorderRadius.circular(Dimens.d12.responsive()),
      child: ColoredBox(
        color: backgrounds[index],
        child: SizedBox(
          width: width,
          height: height,
          child: product.thumbnail.isEmpty
              ? Center(child: fallback)
              : CachedNetworkImage(
                  imageUrl: product.thumbnail,
                  fit: BoxFit.contain,
                  errorWidget: (_, __, ___) => Center(child: fallback),
                ),
        ),
      ),
    );
  }
}
