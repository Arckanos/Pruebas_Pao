import 'package:json_annotation/json_annotation.dart';
import 'item.dart';
import 'payer.dart';

part 'purchase.g.dart';

@JsonSerializable(explicitToJson: true)
class Purchase {
  final String id;
  final String description;
  final DateTime date;
  final List<Item> items;
  final List<Payer> payers;
  final List<String> consumerIds;

  Purchase({
    required this.id,
    required this.description,
    required this.date,
    required this.items,
    required this.payers,
    required this.consumerIds,
  });

  int get totalAmount => items.fold(0, (sum, item) => sum + item.price);

  factory Purchase.fromJson(Map<String, dynamic> json) => _$PurchaseFromJson(json);
  Map<String, dynamic> toJson() => _$PurchaseToJson(this);
}
