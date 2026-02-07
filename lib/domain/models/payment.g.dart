// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Payment _$PaymentFromJson(Map<String, dynamic> json) => Payment(
  id: json['id'] as String,
  fromPersonId: json['fromPersonId'] as String,
  toPersonId: json['toPersonId'] as String,
  amount: (json['amount'] as num).toInt(),
  date: DateTime.parse(json['date'] as String),
);

Map<String, dynamic> _$PaymentToJson(Payment instance) => <String, dynamic>{
  'id': instance.id,
  'fromPersonId': instance.fromPersonId,
  'toPersonId': instance.toPersonId,
  'amount': instance.amount,
  'date': instance.date.toIso8601String(),
};
