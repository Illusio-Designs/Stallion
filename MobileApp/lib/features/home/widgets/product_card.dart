import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../data/models/product_model.dart';
import '../../../domain/cart/cart_provider.dart';
import '../../../domain/product/product_provider.dart';
import '../../../routes/router_helper.dart';
import '../../../routes/routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';
import '../../../utils/color_parser.dart';
import '../../../utils/product_image_url.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/quantity_selector.dart';

class ProductCard extends ConsumerWidget {
  final ProductModel product;
  const ProductCard({super.key, required this.product});

  void _openDetail(BuildContext context, WidgetRef ref) {
    final allProducts = ref.read(productsProvider).products;
    final relatedProducts = allProducts
        .where((p) => p.modelNo == product.modelNo)
        .toList();
    final productsToShow = relatedProducts.isNotEmpty
        ? relatedProducts
        : [product];

    RouterHelper.push(
      context,
      AppRoutes.productDetail.name,
      extra: {'products': productsToShow, 'collectionName': product.modelNo},
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorCodes = ref.watch(productsProvider).colorCodes;
    final quantity = ref.watch(cartProvider).getQuantity(product.productId);
    final isAvailable =
        product.warehouseQty != null && product.warehouseQty! > 0;

    final productColors = colorCodes.where(
      (colorCode) => colorCode.colorCodeId == product.colorCodeId,
    );
    return Container(
      decoration: AppCardDecoration.decoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => _openDetail(context, ref),
            child: Container(
              height: 100,
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(AppCardDecoration.radius),
                ),
              ),
              child: product.imageUrls?.isNotEmpty ?? false
                  ? Image.network(
                      productImageUrl(product.imageUrls!.first),
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          const Center(
                            child: Icon(
                              Icons.image_not_supported_outlined,
                              color: AppColors.textSubtle,
                            ),
                          ),
                    )
                  : const Center(
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        color: AppColors.textSubtle,
                      ),
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => _openDetail(context, ref),
                  child: Text(
                    product.modelNo,
                    style: AppTypography.b5Medium.copyWith(
                      color: AppColors.text,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (var color in productColors)
                      _ColorSwatch(
                        color: ColorParser.colorFromHex(color.colorCode),
                        rawValue: color.colorCode,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                QuantitySelector(
                  quantity: quantity,
                  expanded: true,
                  isAvailable: isAvailable,
                  onIncrement: () {
                    ref
                        .read(cartProvider.notifier)
                        .incrementQuantity(product.productId);
                  },
                  onDecrement: () {
                    ref
                        .read(cartProvider.notifier)
                        .decrementQuantity(product.productId);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  final Color? color;
  final String rawValue;

  const _ColorSwatch({required this.color, required this.rawValue});

  @override
  Widget build(BuildContext context) {
    if (color == null) {
      return Container(
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: AppColors.grey100,
          border: Border.all(color: AppColors.grey300, width: 1),
        ),
        child: Text(
          rawValue,
          style: AppTypography.c1Medium.copyWith(color: AppColors.grey700),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(right: 6),
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        color: color!,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.grey300, width: 1),
      ),
    );
  }
}
