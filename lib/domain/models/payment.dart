import 'package:json_annotation/json_annotation.dart';

part 'payment.g.dart';

@JsonSerializable()
class Payment {
  final String id;
  final String fromPersonId;
  final String toPersonId;
  final int amount;
  final DateTime date;

  Payment({
    required this.id,
    required this.fromPersonId,
    required this.toPersonId,
    required this.amount,
    required this.date,
  });

  factory Payment.fromJson(Map<String, dynamic> json) => _$PaymentFromJson(json);
  Map<String, dynamic> toJson() => _$PaymentToJson(this);
}
