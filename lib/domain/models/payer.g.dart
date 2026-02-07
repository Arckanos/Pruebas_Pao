// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payer.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Payer _$PayerFromJson(Map<String, dynamic> json) => Payer(
  personId: json['personId'] as String,
  amount: (json['amount'] as num).toInt(),
);

Map<String, dynamic> _$PayerToJson(Payer instance) => <String, dynamic>{
  'personId': instance.personId,
  'amount': instance.amount,
};
