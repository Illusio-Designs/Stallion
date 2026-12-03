import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'collection_model.g.dart';

@JsonSerializable()
class CollectionModel extends Equatable {
  @JsonKey(name: 'collection_id')
  final String collectionId;
  @JsonKey(name: 'collection_name')
  final String collectionName;
  @JsonKey(name: 'brand_id')
  final String brandId;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  const CollectionModel({
    required this.collectionId,
    required this.collectionName,
    required this.brandId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CollectionModel.fromJson(Map<String, dynamic> json) =>
      _$CollectionModelFromJson(json);
  Map<String, dynamic> toJson() => _$CollectionModelToJson(this);

  @override
  List<Object?> get props => [
    collectionId,
    collectionName,
    brandId,
    createdAt,
    updatedAt,
  ];
}
