import 'package:json_annotation/json_annotation.dart';

import '../../utils/parsers.dart';

part 'offer_model.g.dart';

/// Offer returned by `POST /api/offers/available` for a given cart.
@JsonSerializable()
class OfferModel {
  @JsonKey(name: 'offer_id')
  final String offerId;
  final String title;
  @JsonKey(name: 'offer_type')
  final String offerType;
  @JsonKey(name: 'discount_amount', fromJson: doubleFromJson)
  final double discountAmount;

  const OfferModel({
    required this.offerId,
    required this.title,
    required this.offerType,
    required this.discountAmount,
  });

  factory OfferModel.fromJson(Map<String, dynamic> json) =>
      _$OfferModelFromJson(json);
  Map<String, dynamic> toJson() => _$OfferModelToJson(this);
}

/// Snapshot of the offer applied on a quote / create-order response.
@JsonSerializable()
class AppliedOfferModel {
  @JsonKey(name: 'offer_id')
  final String offerId;
  @JsonKey(name: 'offer_type')
  final String offerType;
  final String title;
  @JsonKey(fromJson: doubleFromJson)
  final double amount;

  const AppliedOfferModel({
    required this.offerId,
    required this.offerType,
    required this.title,
    required this.amount,
  });

  factory AppliedOfferModel.fromJson(Map<String, dynamic> json) =>
      _$AppliedOfferModelFromJson(json);
  Map<String, dynamic> toJson() => _$AppliedOfferModelToJson(this);
}
