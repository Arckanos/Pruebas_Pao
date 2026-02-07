import 'package:json_annotation/json_annotation.dart';

part 'payer.g.dart';

@JsonSerializable()
class Payer {
  final String personId;
  final int amount;

  Payer({
    required this.personId,
    required this.amount,
  });

  factory Payer.fromJson(Map<String, dynamic> json) => _$PayerFromJson(json);
  Map<String, dynamic> toJson() => _$PayerToJson(this);
}
