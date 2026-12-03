import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'product_filter_model.g.dart';

@JsonSerializable(explicitToJson: true)
class ProductFilterModel extends Equatable {
  @JsonKey(name: 'brand_id')
  final String? brandId;
  @JsonKey(name: 'gender_id')
  final String? genderId;
  @JsonKey(name: 'color_code_id')
  final String? colorCodeId;
  @JsonKey(name: 'shape_id')
  final String? shapeId;
  @JsonKey(name: 'lens_color_id')
  final String? lensColorId;
  @JsonKey(name: 'frame_color_id')
  final String? frameColorId;
  @JsonKey(name: 'frame_type_id')
  final String? frameTypeId;
  @JsonKey(name: 'lens_material_id')
  final String? lensMaterialId;
  @JsonKey(name: 'frame_material_id')
  final String? frameMaterialId;

  /// Kept for local UI state only — backend ignores this filter.
  @JsonKey(name: 'product_type', includeToJson: false)
  final String? productType;
  final PriceRangeModel? price;

  const ProductFilterModel({
    this.brandId,
    this.genderId,
    this.colorCodeId,
    this.shapeId,
    this.lensColorId,
    this.frameColorId,
    this.frameTypeId,
    this.lensMaterialId,
    this.frameMaterialId,
    this.productType,
    this.price,
  });

  factory ProductFilterModel.fromJson(Map<String, dynamic> json) =>
      _$ProductFilterModelFromJson(json);
  Map<String, dynamic> toJson() => _$ProductFilterModelToJson(this);

  bool get hasFilters =>
      brandId != null ||
      genderId != null ||
      colorCodeId != null ||
      shapeId != null ||
      lensColorId != null ||
      frameColorId != null ||
      frameTypeId != null ||
      lensMaterialId != null ||
      frameMaterialId != null ||
      productType != null ||
      price != null;

  @override
  List<Object?> get props => [
    brandId,
    genderId,
    colorCodeId,
    shapeId,
    lensColorId,
    frameColorId,
    frameTypeId,
    lensMaterialId,
    frameMaterialId,
    productType,
    price,
  ];

  @override
  String toString() {
    return 'ProductFilterModel(brandId: $brandId, genderId: $genderId, colorCodeId: $colorCodeId, shapeId: $shapeId, lensColorId: $lensColorId, frameColorId: $frameColorId, frameTypeId: $frameTypeId, lensMaterialId: $lensMaterialId, frameMaterialId: $frameMaterialId, productType: $productType, price: $price)';
  }

  ProductFilterModel copyWith({
    String? brandId,
    String? genderId,
    String? colorCodeId,
    String? shapeId,
    String? lensColorId,
    String? frameColorId,
    String? frameTypeId,
    String? lensMaterialId,
    String? frameMaterialId,
    String? productType,
    PriceRangeModel? price,
    bool clearBrandId = false,
    bool clearGenderId = false,
    bool clearColorCodeId = false,
    bool clearShapeId = false,
    bool clearLensColorId = false,
    bool clearFrameColorId = false,
    bool clearFrameTypeId = false,
    bool clearLensMaterialId = false,
    bool clearFrameMaterialId = false,
    bool clearProductType = false,
    bool clearPrice = false,
  }) => ProductFilterModel(
    brandId: clearBrandId ? null : (brandId ?? this.brandId),
    genderId: clearGenderId ? null : (genderId ?? this.genderId),
    colorCodeId: clearColorCodeId ? null : (colorCodeId ?? this.colorCodeId),
    shapeId: clearShapeId ? null : (shapeId ?? this.shapeId),
    lensColorId: clearLensColorId ? null : (lensColorId ?? this.lensColorId),
    frameColorId: clearFrameColorId
        ? null
        : (frameColorId ?? this.frameColorId),
    frameTypeId: clearFrameTypeId ? null : (frameTypeId ?? this.frameTypeId),
    lensMaterialId: clearLensMaterialId
        ? null
        : (lensMaterialId ?? this.lensMaterialId),
    frameMaterialId: clearFrameMaterialId
        ? null
        : (frameMaterialId ?? this.frameMaterialId),
    productType: clearProductType ? null : (productType ?? this.productType),
    price: clearPrice ? null : (price ?? this.price),
  );
}

@JsonSerializable(explicitToJson: true)
class PriceRangeModel extends Equatable {
  final double min;
  final double max;

  const PriceRangeModel({required this.min, required this.max});

  factory PriceRangeModel.fromJson(Map<String, dynamic> json) =>
      _$PriceRangeModelFromJson(json);
  Map<String, dynamic> toJson() => _$PriceRangeModelToJson(this);

  @override
  List<Object?> get props => [min, max];
}
