// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductModel _$ProductModelFromJson(Map<String, dynamic> json) => ProductModel(
  productId: json['product_id'] as String,
  modelNo: json['model_no'] as String,
  genderId: (json['gender_id'] as num?)?.toInt(),
  colorCodeId: (json['color_code_id'] as num?)?.toInt(),
  shapeId: (json['shape_id'] as num?)?.toInt(),
  lensColorId: (json['lens_color_id'] as num?)?.toInt(),
  frameColorId: (json['frame_color_id'] as num?)?.toInt(),
  frameTypeId: (json['frame_type_id'] as num?)?.toInt(),
  lensMaterialId: (json['lens_material_id'] as num?)?.toInt(),
  frameMaterialId: (json['frame_material_id'] as num?)?.toInt(),
  imageUrls: _imageUrlsFromJson(json['image_urls']),
  mrp: json['mrp'] as String?,
  whp: json['whp'] as String?,
  sizeMm: json['size_mm'] as String?,
  warehouseQty: (json['warehouse_qty'] as num?)?.toInt(),
  trayQty: (json['tray_qty'] as num?)?.toInt(),
  totalQty: (json['total_qty'] as num?)?.toInt(),
  status: json['status'] as String?,
  brandId: json['brand_id'] as String?,
  collectionId: json['collection_id'] as String?,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$ProductModelToJson(ProductModel instance) =>
    <String, dynamic>{
      'product_id': instance.productId,
      'model_no': instance.modelNo,
      'gender_id': instance.genderId,
      'color_code_id': instance.colorCodeId,
      'shape_id': instance.shapeId,
      'lens_color_id': instance.lensColorId,
      'frame_color_id': instance.frameColorId,
      'frame_type_id': instance.frameTypeId,
      'lens_material_id': instance.lensMaterialId,
      'frame_material_id': instance.frameMaterialId,
      'image_urls': instance.imageUrls,
      'mrp': instance.mrp,
      'whp': instance.whp,
      'size_mm': instance.sizeMm,
      'warehouse_qty': instance.warehouseQty,
      'tray_qty': instance.trayQty,
      'total_qty': instance.totalQty,
      'status': instance.status,
      'brand_id': instance.brandId,
      'collection_id': instance.collectionId,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };
