// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'offer_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OfferModel _$OfferModelFromJson(Map<String, dynamic> json) => OfferModel(
  offerId: json['offer_id'] as String,
  title: json['title'] as String,
  offerType: json['offer_type'] as String,
  discountAmount: doubleFromJson(json['discount_amount']),
);

Map<String, dynamic> _$OfferModelToJson(OfferModel instance) =>
    <String, dynamic>{
      'offer_id': instance.offerId,
      'title': instance.title,
      'offer_type': instance.offerType,
      'discount_amount': instance.discountAmount,
    };

AppliedOfferModel _$AppliedOfferModelFromJson(Map<String, dynamic> json) =>
    AppliedOfferModel(
      offerId: json['offer_id'] as String,
      offerType: json['offer_type'] as String,
      title: json['title'] as String,
      amount: doubleFromJson(json['amount']),
    );

Map<String, dynamic> _$AppliedOfferModelToJson(AppliedOfferModel instance) =>
    <String, dynamic>{
      'offer_id': instance.offerId,
      'offer_type': instance.offerType,
      'title': instance.title,
      'amount': instance.amount,
    };
