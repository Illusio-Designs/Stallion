import 'dart:convert';

import 'package:json_annotation/json_annotation.dart';

part 'product_model.g.dart';

@JsonSerializable()
class ProductModel {
  @JsonKey(name: 'product_id')
  final String productId;
  @JsonKey(name: 'model_no')
  final String modelNo;
  @JsonKey(name: 'gender_id')
  final int? genderId;
  @JsonKey(name: 'color_code_id')
  final int? colorCodeId;
  @JsonKey(name: 'shape_id')
  final int? shapeId;
  @JsonKey(name: 'lens_color_id')
  final int? lensColorId;
  @JsonKey(name: 'frame_color_id')
  final int? frameColorId;
  @JsonKey(name: 'frame_type_id')
  final int? frameTypeId;
  @JsonKey(name: 'lens_material_id')
  final int? lensMaterialId;
  @JsonKey(name: 'frame_material_id')
  final int? frameMaterialId;
  @JsonKey(name: 'image_urls', fromJson: _imageUrlsFromJson)
  final List<String>? imageUrls;
  final String? mrp;
  final String? whp;
  @JsonKey(name: 'size_mm')
  final String? sizeMm;
  @JsonKey(name: 'warehouse_qty')
  final int? warehouseQty;
  @JsonKey(name: 'tray_qty')
  final int? trayQty;
  @JsonKey(name: 'total_qty')
  final int? totalQty;
  final String? status;
  @JsonKey(name: 'brand_id')
  final String? brandId;
  @JsonKey(name: 'collection_id')
  final String? collectionId;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  ProductModel({
    required this.productId,
    required this.modelNo,
    this.genderId,
    this.colorCodeId,
    this.shapeId,
    this.lensColorId,
    this.frameColorId,
    this.frameTypeId,
    this.lensMaterialId,
    this.frameMaterialId,
    this.imageUrls,
    this.mrp,
    this.whp,
    this.sizeMm,
    this.warehouseQty,
    this.trayQty,
    this.totalQty,
    this.status,
    this.brandId,
    this.collectionId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) =>
      _$ProductModelFromJson(json);
  Map<String, dynamic> toJson() => _$ProductModelToJson(this);
}

List<String>? _imageUrlsFromJson(dynamic value) {
  if (value == null) return null;

  // Already a list
  if (value is List) {
    final parsed = value
        .map((e) => _normalizeImagePath(e.toString()))
        .whereType<String>()
        .toList();
    return parsed.isEmpty ? null : parsed;
  }

  // Sometimes comes as a JSON-encoded string, e.g.
  // "[\"/uploads/products/foo.jpg\"]"
  if (value is String) {
    var trimmed = value.trim();
    if (trimmed.isEmpty) return null;

    // Server can return a double-encoded JSON string like:
    // "\"[\\\"/uploads/products/a.webp\\\"]\""
    for (var i = 0; i < 3; i++) {
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is List) {
          final parsed = decoded
              .map((e) => _normalizeImagePath(e.toString()))
              .whereType<String>()
              .toList();
          return parsed.isEmpty ? null : parsed;
        }
        if (decoded is String) {
          trimmed = decoded.trim();
          continue;
        }
        final single = _normalizeImagePath(decoded.toString());
        return single == null ? null : [single];
      } catch (_) {
        break;
      }
    }

    // Not valid JSON, fallback to cleaned raw value
    final single = _normalizeImagePath(trimmed);
    return single == null ? null : [single];
  }

  return null;
}

String? _normalizeImagePath(String raw) {
  var v = raw.trim();
  if (v.isEmpty || v == '[]' || v == 'null') return null;
  // Remove wrapping quotes if any
  if (v.length >= 2 &&
      ((v.startsWith('"') && v.endsWith('"')) ||
          (v.startsWith("'") && v.endsWith("'")))) {
    v = v.substring(1, v.length - 1).trim();
  }
  // Unescape slashes and quotes
  v = v.replaceAll(r'\/', '/').replaceAll(r'\"', '"');
  if (v.isEmpty || v == '[]' || v == 'null') return null;
  return v;
}
