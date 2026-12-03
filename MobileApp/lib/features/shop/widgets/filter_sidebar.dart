import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../data/models/product_filter_model.dart';
import '../../../data/models/shape_model.dart';
import '../../../domain/product/product_provider.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';
import '../../../utils/color_parser.dart';
import '../../../utils/responsive.dart';

class FilterSidebar extends HookConsumerWidget {
  final ProductFilterModel? initialFilter;
  final void Function(ProductFilterModel?) onApplyFilter;

  const FilterSidebar({
    super.key,
    this.initialFilter,
    required this.onApplyFilter,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productState = ref.watch(productsProvider);

    // Price range
    final priceRange = useState<RangeValues>(
      RangeValues(
        initialFilter?.price?.min ?? 553,
        initialFilter?.price?.max ?? 4766,
      ),
    );

    // Selected filters
    final selectedBrand = useState<String?>(initialFilter?.brandId);
    final selectedFrameMaterial = useState<String?>(
      initialFilter?.frameMaterialId,
    );
    final selectedShape = useState<String?>(initialFilter?.shapeId);
    final selectedFrameType = useState<String?>(initialFilter?.frameTypeId);
    final selectedGender = useState<String?>(initialFilter?.genderId);
    final selectedLensColor = useState<String?>(initialFilter?.lensColorId);
    final selectedLensMaterial = useState<String?>(
      initialFilter?.lensMaterialId,
    );
    final selectedFrameColor = useState<String?>(initialFilter?.frameColorId);
    final selectedProductType = useState<String?>(initialFilter?.productType);

    void resetFilters() {
      priceRange.value = const RangeValues(553, 4766);
      selectedBrand.value = null;
      selectedFrameMaterial.value = null;
      selectedShape.value = null;
      selectedFrameType.value = null;
      selectedGender.value = null;
      selectedLensColor.value = null;
      selectedLensMaterial.value = null;
      selectedFrameColor.value = null;
      selectedProductType.value = null;
    }

    ProductFilterModel? buildFilter() {
      final hasAnyFilter =
          selectedBrand.value != null ||
          selectedFrameMaterial.value != null ||
          selectedShape.value != null ||
          selectedFrameType.value != null ||
          selectedGender.value != null ||
          selectedLensColor.value != null ||
          selectedLensMaterial.value != null ||
          selectedFrameColor.value != null ||
          selectedProductType.value != null ||
          priceRange.value.start != 553 ||
          priceRange.value.end != 4766;

      if (!hasAnyFilter) return null;

      return ProductFilterModel(
        brandId: selectedBrand.value,
        frameMaterialId: selectedFrameMaterial.value,
        shapeId: selectedShape.value,
        frameTypeId: selectedFrameType.value,
        genderId: selectedGender.value,
        lensColorId: selectedLensColor.value,
        lensMaterialId: selectedLensMaterial.value,
        frameColorId: selectedFrameColor.value,
        productType: selectedProductType.value,
        price: priceRange.value.start != 553
            ? PriceRangeModel(
                min: priceRange.value.start,
                max: priceRange.value.end,
              )
            : null,
      );
    }

    final panelWidth = context.screenWidth >= Breakpoints.phone
        ? Breakpoints.filterPanelMax.clamp(320.0, context.screenWidth * 0.45)
        : context.screenWidth;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Align(
        alignment: Alignment.centerRight,
        child: Container(
          width: panelWidth,
          color: AppColors.surface,
          child: SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Filter',
                        style: AppTypography.h5Bold.copyWith(
                          color: AppColors.text,
                        ),
                      ),
                      GestureDetector(
                        onTap: resetFilters,
                        child: Text(
                          'RESET',
                          style: AppTypography.b5Medium.copyWith(
                            color: AppColors.text,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(color: AppColors.border, height: 1),
                // Filter Content
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 16),
                        // Price Range
                        _FilterSection(
                          title: 'Price',
                          child: Column(
                            children: [
                              SliderTheme(
                                data: SliderTheme.of(context).copyWith(
                                  activeTrackColor: AppColors.text,
                                  inactiveTrackColor: AppColors.border,
                                  thumbColor: AppColors.text,
                                  overlayColor: AppColors.border,
                                  rangeThumbShape:
                                      const RoundRangeSliderThumbShape(
                                        enabledThumbRadius: 8,
                                      ),
                                  rangeTrackShape:
                                      const RoundedRectRangeSliderTrackShape(),
                                ),
                                child: RangeSlider(
                                  values: priceRange.value,
                                  min: 0,
                                  max: 10000,
                                  onChanged: (values) {
                                    priceRange.value = values;
                                  },
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: _PriceInputBox(
                                      value: priceRange.value.start.toInt(),
                                      prefix: '₹',
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: _PriceInputBox(
                                      value: priceRange.value.end.toInt(),
                                      prefix: '₹',
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // Brands
                        _FilterSection(
                          title: 'Brands',
                          child: _CheckboxGroup(
                            options: productState.brands
                                .map(
                                  (brand) => FilterOption(
                                    id: brand.brandId,
                                    label: brand.brandName,
                                  ),
                                )
                                .toList(),
                            selectedId: selectedBrand.value,
                            onChanged: (id) => selectedBrand.value = id,
                          ),
                        ),

                        // Frame Material
                        _FilterSection(
                          title: 'Frame Material',
                          child: _CheckboxGroup(
                            options: productState.frameMaterials
                                .map(
                                  (material) => FilterOption(
                                    id: material.frameMaterialId.toString(),
                                    label: material.frameMaterial,
                                  ),
                                )
                                .toList(),
                            selectedId: selectedFrameMaterial.value,
                            onChanged: (id) => selectedFrameMaterial.value = id,
                          ),
                        ),

                        // Shape
                        _FilterSection(
                          title: 'Shape',
                          child: _ShapeSelector(
                            shapes: productState.shapes,
                            selectedId: selectedShape.value,
                            onChanged: (id) => selectedShape.value = id,
                          ),
                        ),

                        // Type (Frame Type)
                        _FilterSection(
                          title: 'Type',
                          child: _CheckboxGroup(
                            options: productState.frameTypes
                                .map(
                                  (type) => FilterOption(
                                    id: type.frameTypeId.toString(),
                                    label: type.frameType,
                                  ),
                                )
                                .toList(),
                            selectedId: selectedFrameType.value,
                            onChanged: (id) => selectedFrameType.value = id,
                          ),
                        ),

                        // Gender
                        _FilterSection(
                          title: 'Gender',
                          child: _CheckboxGroup(
                            options: const [
                              FilterOption(id: '1', label: 'Men'),
                              FilterOption(id: '2', label: 'Women'),
                              FilterOption(id: '3', label: 'Kids'),
                            ],
                            selectedId: selectedGender.value,
                            onChanged: (id) => selectedGender.value = id,
                          ),
                        ),

                        // Lens Colour
                        _FilterSection(
                          title: 'Lens Colour',
                          child: _ColorSelector(
                            colors: productState.lensColors
                                .map(
                                  (lensColor) => ColorOption(
                                    id: lensColor.lensColorId.toString(),
                                    color: ColorParser.colorFromHex(
                                      lensColor.lensColor,
                                    ),
                                    label: lensColor.lensColor,
                                  ),
                                )
                                .toList(),
                            selectedId: selectedLensColor.value,
                            onChanged: (id) => selectedLensColor.value = id,
                          ),
                        ),

                        // Lens Material
                        _FilterSection(
                          title: 'Lens Material',
                          child: _CheckboxGroup(
                            options: productState.lensMaterials
                                .map(
                                  (material) => FilterOption(
                                    id: material.lensMaterialId.toString(),
                                    label: material.lensMaterial,
                                  ),
                                )
                                .toList(),
                            selectedId: selectedLensMaterial.value,
                            onChanged: (id) => selectedLensMaterial.value = id,
                          ),
                        ),

                        // Frame Colour
                        _FilterSection(
                          title: 'Frame Colour',
                          child: _ColorSelector(
                            colors: productState.frameColors
                                .map(
                                  (frameColor) => ColorOption(
                                    id: frameColor.frameColorId.toString(),
                                    color: ColorParser.colorFromHex(
                                      frameColor.frameColor,
                                    ),
                                    label: frameColor.frameColor,
                                  ),
                                )
                                .toList(),
                            selectedId: selectedFrameColor.value,
                            onChanged: (id) => selectedFrameColor.value = id,
                          ),
                        ),

                        // Product Type
                        _FilterSection(
                          title: 'Product Type',
                          child: _CheckboxGroup(
                            options: const [
                              FilterOption(id: '1', label: 'Sunglasses'),
                              FilterOption(id: '2', label: 'Eyeglasses'),
                              FilterOption(id: '3', label: 'Riding Goggles'),
                              FilterOption(id: '4', label: 'Safety Goggles'),
                            ],
                            selectedId: selectedProductType.value,
                            onChanged: (id) => selectedProductType.value = id,
                          ),
                        ),

                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
                // Apply Button
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: AppColors.border, width: 1),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            elevation: 0,
                            side: const BorderSide(
                              color: AppColors.text,
                              width: 1,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            'Cancel',
                            style: AppTypography.b4Medium.copyWith(
                              color: AppColors.text,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            final filter = buildFilter();
                            onApplyFilter(filter);
                            Navigator.of(context).pop();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            'Apply Filter',
                            style: AppTypography.b4Medium.copyWith(
                              color: AppColors.textOnPrimary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterSection extends StatefulWidget {
  final String title;
  final Widget child;

  const _FilterSection({required this.title, required this.child});

  @override
  State<_FilterSection> createState() => _FilterSectionState();
}

class _FilterSectionState extends State<_FilterSection> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => setState(() => _isExpanded = !_isExpanded),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.title,
                  style: AppTypography.b4Medium.copyWith(color: AppColors.text),
                ),
                Icon(
                  _isExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: AppColors.text,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
        if (_isExpanded) widget.child,
        const Divider(color: AppColors.surfaceMuted, height: 24),
      ],
    );
  }
}

class FilterOption {
  final String id;
  final String label;

  const FilterOption({required this.id, required this.label});
}

class _CheckboxGroup extends StatelessWidget {
  final List<FilterOption> options;
  final String? selectedId;
  final void Function(String?) onChanged;

  const _CheckboxGroup({
    required this.options,
    required this.selectedId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: options.map((option) {
        final isSelected = selectedId == option.id;
        return GestureDetector(
          onTap: () {
            onChanged(isSelected ? null : option.id);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textSubtle,
                      width: 1.5,
                    ),
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, size: 14, color: AppColors.text)
                      : null,
                ),
                const SizedBox(width: 12),
                Text(
                  option.label,
                  style: AppTypography.b5Regular.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _PriceInputBox extends StatelessWidget {
  final int value;
  final String prefix;

  const _PriceInputBox({required this.value, required this.prefix});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Text(
        '$prefix$value',
        style: AppTypography.b5Regular.copyWith(color: AppColors.text),
      ),
    );
  }
}

class ColorOption {
  final String id;
  final Color? color;
  final String label;

  const ColorOption({
    required this.id,
    required this.color,
    required this.label,
  });
}

class _ColorSelector extends StatelessWidget {
  final List<ColorOption> colors;
  final String? selectedId;
  final void Function(String?) onChanged;

  const _ColorSelector({
    required this.colors,
    required this.selectedId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: colors.map((colorOption) {
        final isSelected = selectedId == colorOption.id;
        return GestureDetector(
          onTap: () {
            onChanged(isSelected ? null : colorOption.id);
          },
          child: Container(
            width: colorOption.color == null ? null : 28,
            height: colorOption.color == null ? null : 28,
            constraints: const BoxConstraints(minHeight: 28),
            padding: colorOption.color == null
                ? const EdgeInsets.symmetric(horizontal: 8, vertical: 4)
                : EdgeInsets.zero,
            decoration: BoxDecoration(
              color: colorOption.color ?? AppColors.surfaceMuted,
              shape: colorOption.color == null
                  ? BoxShape.rectangle
                  : BoxShape.circle,
              borderRadius: colorOption.color == null
                  ? BorderRadius.circular(20)
                  : null,
              border: Border.all(
                color: isSelected ? AppColors.text : Colors.transparent,
                width: 2,
              ),
            ),
            child: colorOption.color == null
                ? Text(
                    colorOption.label,
                    style: AppTypography.c1Medium.copyWith(
                      color: AppColors.text,
                    ),
                  )
                : null,
          ),
        );
      }).toList(),
    );
  }
}

class _ShapeSelector extends StatelessWidget {
  final List<ShapeModel> shapes;
  final String? selectedId;
  final void Function(String?) onChanged;

  const _ShapeSelector({
    required this.shapes,
    required this.selectedId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.3,
      ),
      itemCount: shapes.length,
      itemBuilder: (context, index) {
        final shape = shapes[index];
        final shapeId = shape.shapeId.toString();
        final shapeName = shape.shapeName;
        final isSelected = selectedId == shapeId;
        return GestureDetector(
          onTap: () {
            onChanged(isSelected ? null : shapeId);
          },
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? AppColors.text : AppColors.border,
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Glasses icon placeholder
                const Icon(
                  Icons.visibility,
                  color: AppColors.textMuted,
                  size: 40,
                ),
                const SizedBox(height: 8),
                Text(
                  shapeName,
                  style: AppTypography.c1Medium.copyWith(color: AppColors.text),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Show the filter sidebar as a full-width modal from the right
void showFilterSidebar(
  BuildContext context, {
  ProductFilterModel? initialFilter,
  required void Function(ProductFilterModel?) onApplyFilter,
}) {
  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Filter',
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (context, animation, secondaryAnimation) {
      return FilterSidebar(
        initialFilter: initialFilter,
        onApplyFilter: onApplyFilter,
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: animation, curve: Curves.easeInOut)),
        child: child,
      );
    },
  );
}
