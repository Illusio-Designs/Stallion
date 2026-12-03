import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../data/models/brand_model.dart';
import '../../../data/models/frame_color_model.dart';
import '../../../data/models/frame_material_model.dart';
import '../../../data/models/frame_type_model.dart';
import '../../../data/models/lens_color_model.dart';
import '../../../data/models/lens_material_model.dart';
import '../../../data/models/product_model.dart';
import '../../../data/models/shape_model.dart';
import '../../../domain/cart/cart_provider.dart';
import '../../../domain/product/product_provider.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';
import '../../../utils/color_parser.dart';
import '../../../utils/product_image_url.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/quantity_selector.dart';

class ProductDetailCard extends HookConsumerWidget {
  final ProductModel product;
  final bool isCompact;

  const ProductDetailCard({
    super.key,
    required this.product,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartState = ref.watch(cartProvider);
    final productState = ref.watch(productsProvider);
    final quantity = cartState.getQuantity(product.productId);
    final isExpanded = useState(false);
    final carouselIndex = useState(0);
    final isAvailable =
        product.warehouseQty != null && product.warehouseQty! > 0;
    final inCart = quantity > 0;
    final imageUrls = product.imageUrls ?? <String>[];
    final imageHeight = isCompact ? 120.0 : 180.0;

    final brandName = _lookupBrand(productState.brands, product.brandId);
    final frameType = _lookupFrameType(
      productState.frameTypes,
      product.frameTypeId,
    );
    final shape = _lookupShape(productState.shapes, product.shapeId);
    final frameColor = _lookupFrameColor(
      productState.frameColors,
      product.frameColorId,
    );
    final lensColor = _lookupLensColor(
      productState.lensColors,
      product.lensColorId,
    );
    final lensMaterial = _lookupLensMaterial(
      productState.lensMaterials,
      product.lensMaterialId,
    );
    final frameMaterial = _lookupFrameMaterial(
      productState.frameMaterials,
      product.frameMaterialId,
    );
    final gender = _genderLabel(product.genderId);

    final productColors = productState.colorCodes.where(
      (colorCode) => colorCode.colorCodeId == product.colorCodeId,
    );

    final primarySpecs = [
      _SpecItem(label: 'Brand', value: brandName),
      _SpecItem(label: 'Type', value: frameType),
      _SpecItem(label: 'Gender', value: gender),
      _SpecItem(label: 'Shape', value: shape),
    ];

    final expandedSpecs = [
      _SpecItem(label: 'Frame Colour', value: frameColor),
      _SpecItem(label: 'Lens Colour', value: lensColor),
      _SpecItem(label: 'Size', value: product.sizeMm ?? 'N/A'),
      _SpecItem(label: 'Lens Material', value: lensMaterial),
      _SpecItem(label: 'Frame Material', value: frameMaterial),
    ];

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      decoration:
          AppCardDecoration.decoration(
            color: inCart ? AppColors.primary50 : AppColors.surface,
          ).copyWith(
            border: Border.all(
              color: inCart ? AppColors.primary : AppColors.border,
              width: inCart ? 1.5 : 1,
            ),
          ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ProductImageSection(
            imageUrls: imageUrls,
            imageHeight: imageHeight,
            carouselIndex: carouselIndex.value,
            onPageChanged: (index) => carouselIndex.value = index,
            isAvailable: isAvailable,
            warehouseQty: product.warehouseQty,
          ),
          Padding(
            padding: EdgeInsets.all(isCompact ? 12 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.modelNo,
                            style:
                                (isCompact
                                        ? AppTypography.b4Medium
                                        : AppTypography.h6SemiBold)
                                    .copyWith(color: AppColors.text),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            brandName,
                            style: AppTypography.c1Regular.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (inCart)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'In cart',
                          style: AppTypography.c1Medium.copyWith(
                            color: AppColors.textOnPrimary,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _PriceTile(
                        label: 'MRP',
                        value: product.mrp,
                        isCompact: isCompact,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _PriceTile(
                        label: 'WHP',
                        value: product.whp,
                        highlighted: true,
                        isCompact: isCompact,
                      ),
                    ),
                  ],
                ),
                if (productColors.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final color in productColors)
                        _ColorSwatch(
                          color: ColorParser.colorFromHex(color.colorCode),
                          rawValue: color.colorCode,
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final spec in primarySpecs)
                      if (spec.value != 'N/A')
                        _InfoChip(label: spec.label, value: spec.value),
                  ],
                ),
                const SizedBox(height: 12),
                AnimatedSize(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  alignment: Alignment.topCenter,
                  child: isExpanded.value
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'SPECIFICATIONS',
                              style: AppTypography.c1Medium.copyWith(
                                color: AppColors.textSubtle,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _SpecGrid(
                              specs: expandedSpecs,
                              isCompact: isCompact,
                            ),
                          ],
                        )
                      : const SizedBox.shrink(),
                ),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => isExpanded.value = !isExpanded.value,
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            isExpanded.value
                                ? 'Show less details'
                                : 'Show more details',
                            style: AppTypography.b5Medium.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          AnimatedRotation(
                            turns: isExpanded.value ? 0.5 : 0,
                            duration: const Duration(milliseconds: 200),
                            child: const Icon(
                              Icons.keyboard_arrow_down,
                              color: AppColors.primary,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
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

  String _lookupBrand(List<BrandModel> brands, String? brandId) {
    if (brandId == null) return 'N/A';
    final match = brands.where((b) => b.brandId == brandId);
    return match.isEmpty ? 'N/A' : match.first.brandName;
  }

  String _lookupFrameType(List<FrameTypeModel> frameTypes, int? frameTypeId) {
    if (frameTypeId == null) return 'N/A';
    final match = frameTypes.where((t) => t.frameTypeId == frameTypeId);
    return match.isEmpty ? 'N/A' : match.first.frameType;
  }

  String _lookupShape(List<ShapeModel> shapes, int? shapeId) {
    if (shapeId == null) return 'N/A';
    final match = shapes.where((s) => s.shapeId == shapeId);
    return match.isEmpty ? 'N/A' : match.first.shapeName;
  }

  String _lookupFrameColor(
    List<FrameColorModel> frameColors,
    int? frameColorId,
  ) {
    if (frameColorId == null) return 'N/A';
    final match = frameColors.where((c) => c.frameColorId == frameColorId);
    return match.isEmpty ? 'N/A' : match.first.frameColor;
  }

  String _lookupLensColor(List<LensColorModel> lensColors, int? lensColorId) {
    if (lensColorId == null) return 'N/A';
    final match = lensColors.where((c) => c.lensColorId == lensColorId);
    return match.isEmpty ? 'N/A' : match.first.lensColor;
  }

  String _lookupLensMaterial(
    List<LensMaterialModel> lensMaterials,
    int? lensMaterialId,
  ) {
    if (lensMaterialId == null) return 'N/A';
    final match = lensMaterials.where(
      (m) => m.lensMaterialId == lensMaterialId,
    );
    return match.isEmpty ? 'N/A' : match.first.lensMaterial;
  }

  String _lookupFrameMaterial(
    List<FrameMaterialModel> frameMaterials,
    int? frameMaterialId,
  ) {
    if (frameMaterialId == null) return 'N/A';
    final match = frameMaterials.where(
      (m) => m.frameMaterialId == frameMaterialId,
    );
    return match.isEmpty ? 'N/A' : match.first.frameMaterial;
  }

  String _genderLabel(int? genderId) {
    switch (genderId) {
      case 1:
        return 'Men';
      case 2:
        return 'Women';
      case 3:
        return 'Unisex';
      default:
        return 'N/A';
    }
  }
}

class _SpecItem {
  final String label;
  final String value;

  const _SpecItem({required this.label, required this.value});
}

class _ProductImageSection extends StatelessWidget {
  final List<String> imageUrls;
  final double imageHeight;
  final int carouselIndex;
  final ValueChanged<int> onPageChanged;
  final bool isAvailable;
  final int? warehouseQty;

  const _ProductImageSection({
    required this.imageUrls,
    required this.imageHeight,
    required this.carouselIndex,
    required this.onPageChanged,
    required this.isAvailable,
    required this.warehouseQty,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppCardDecoration.radius),
      ),
      child: Stack(
        children: [
          Container(
            height: imageHeight,
            width: double.infinity,
            color: AppColors.grey50,
            child: imageUrls.isEmpty
                ? const Center(
                    child: Icon(
                      Icons.image_not_supported_outlined,
                      size: 48,
                      color: AppColors.grey400,
                    ),
                  )
                : imageUrls.length == 1
                ? Image.network(
                    productImageUrl(imageUrls.first),
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Center(
                      child: Icon(
                        Icons.broken_image_outlined,
                        size: 40,
                        color: AppColors.textSubtle,
                      ),
                    ),
                  )
                : CarouselSlider(
                    options: CarouselOptions(
                      height: imageHeight,
                      viewportFraction: 1,
                      enableInfiniteScroll: false,
                      onPageChanged: (index, _) => onPageChanged(index),
                    ),
                    items: imageUrls.map((url) {
                      return Image.network(
                        productImageUrl(url),
                        fit: BoxFit.contain,
                        width: double.infinity,
                        errorBuilder: (_, __, ___) => const Center(
                          child: Icon(
                            Icons.broken_image_outlined,
                            size: 40,
                            color: AppColors.textSubtle,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
          ),
          Positioned(
            top: 10,
            left: 10,
            child: _StockBadge(
              isAvailable: isAvailable,
              warehouseQty: warehouseQty,
            ),
          ),
          if (imageUrls.length > 1)
            Positioned(
              bottom: 10,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(imageUrls.length, (index) {
                  final isActive = index == carouselIndex;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: isActive ? 18 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: isActive ? AppColors.primary : AppColors.grey300,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }
}

class _StockBadge extends StatelessWidget {
  final bool isAvailable;
  final int? warehouseQty;

  const _StockBadge({required this.isAvailable, required this.warehouseQty});

  @override
  Widget build(BuildContext context) {
    final bgColor = isAvailable ? AppColors.successSoft : AppColors.errorSoft;
    final textColor = isAvailable ? AppColors.success : AppColors.error;
    final label = isAvailable
        ? (warehouseQty != null && warehouseQty! > 0 ? 'In stock' : 'Available')
        : 'Out of stock';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: textColor.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isAvailable ? Icons.check_circle_outline : Icons.cancel_outlined,
            size: 14,
            color: textColor,
          ),
          const SizedBox(width: 4),
          Text(label, style: AppTypography.c1Medium.copyWith(color: textColor)),
        ],
      ),
    );
  }
}

class _PriceTile extends StatelessWidget {
  final String label;
  final String? value;
  final bool highlighted;
  final bool isCompact;

  const _PriceTile({
    required this.label,
    required this.value,
    this.highlighted = false,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 10 : 12,
        vertical: isCompact ? 8 : 10,
      ),
      decoration: BoxDecoration(
        color: highlighted ? AppColors.primary50 : AppColors.grey50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: highlighted ? AppColors.primary200 : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.c1Regular.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: 2),
          Text(
            value != null ? '₹$value' : 'N/A',
            style: (isCompact ? AppTypography.b5Medium : AppTypography.b4Medium)
                .copyWith(
                  color: highlighted ? AppColors.primary : AppColors.text,
                ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final String value;

  const _InfoChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.grey100,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label: ',
              style: AppTypography.c1Regular.copyWith(
                color: AppColors.textMuted,
              ),
            ),
            TextSpan(
              text: value,
              style: AppTypography.c1Medium.copyWith(color: AppColors.text),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpecGrid extends StatelessWidget {
  final List<_SpecItem> specs;
  final bool isCompact;

  const _SpecGrid({required this.specs, required this.isCompact});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = isCompact ? 1 : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: specs.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: isCompact ? 4 : 3.2,
          ),
          itemBuilder: (context, index) {
            final spec = specs[index];
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.grey50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    spec.label,
                    style: AppTypography.c1Regular.copyWith(
                      color: AppColors.textMuted,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    spec.value,
                    style: AppTypography.c1Medium.copyWith(
                      color: AppColors.text,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            );
          },
        );
      },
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
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: AppColors.grey100,
          border: Border.all(color: AppColors.grey300),
        ),
        child: Text(
          rawValue,
          style: AppTypography.c1Medium.copyWith(color: AppColors.grey700),
        ),
      );
    }

    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.grey300, width: 1.5),
      ),
    );
  }
}
