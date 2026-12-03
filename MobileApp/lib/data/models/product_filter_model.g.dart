// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_filter_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductFilterModel _$ProductFilterModelFromJson(Map<String, dynamic> json) =>
    ProductFilterModel(
      brandId: json['brand_id'] as String?,
      genderId: json['gender_id'] as String?,
      colorCodeId: json['color_code_id'] as String?,
      shapeId: json['shape_id'] as String?,
      lensColorId: json['lens_color_id'] as String?,
      frameColorId: json['frame_color_id'] as String?,
      frameTypeId: json['frame_type_id'] as String?,
      lensMaterialId: json['lens_material_id'] as String?,
      frameMaterialId: json['frame_material_id'] as String?,
      productType: json['product_type'] as String?,
      price: json['price'] == null
          ? null
          : PriceRangeModel.fromJson(json['price'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ProductFilterModelToJson(ProductFilterModel instance) =>
    <String, dynamic>{
      'brand_id': instance.brandId,
      'gender_id': instance.genderId,
      'color_code_id': instance.colorCodeId,
      'shape_id': instance.shapeId,
      'lens_color_id': instance.lensColorId,
      'frame_color_id': instance.frameColorId,
      'frame_type_id': instance.frameTypeId,
      'lens_material_id': instance.lensMaterialId,
      'frame_material_id': instance.frameMaterialId,
      'price': instance.price?.toJson(),
    };

PriceRangeModel _$PriceRangeModelFromJson(Map<String, dynamic> json) =>
    PriceRangeModel(
      min: (json['min'] as num).toDouble(),
      max: (json['max'] as num).toDouble(),
    );

Map<String, dynamic> _$PriceRangeModelToJson(PriceRangeModel instance) =>
    <String, dynamic>{'min': instance.min, 'max': instance.max};
