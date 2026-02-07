// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'purchase.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Purchase _$PurchaseFromJson(Map<String, dynamic> json) => Purchase(
  id: json['id'] as String,
  description: json['description'] as String,
  date: DateTime.parse(json['date'] as String),
  items: (json['items'] as List<dynamic>)
      .map((e) => Item.fromJson(e as Map<String, dynamic>))
      .toList(),
  payers: (json['payers'] as List<dynamic>)
      .map((e) => Payer.fromJson(e as Map<String, dynamic>))
      .toList(),
  consumerIds: (json['consumerIds'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
);

Map<String, dynamic> _$PurchaseToJson(Purchase instance) => <String, dynamic>{
  'id': instance.id,
  'description': instance.description,
  'date': instance.date.toIso8601String(),
  'items': instance.items.map((e) => e.toJson()).toList(),
  'payers': instance.payers.map((e) => e.toJson()).toList(),
  'consumerIds': instance.consumerIds,
};
