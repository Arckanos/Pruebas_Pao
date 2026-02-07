import 'package:json_annotation/json_annotation.dart';
import 'person.dart';
import 'purchase.dart';
import 'payment.dart';

part 'group.g.dart';

@JsonSerializable(explicitToJson: true)
class Group {
  final String id;
  final String name;
  final List<Person> members;
  final List<Purchase> purchases;
  final List<Payment> payments;

  Group({
    required this.id,
    required this.name,
    required this.members,
    this.purchases = const [],
    this.payments = const [],
  });

  factory Group.fromJson(Map<String, dynamic> json) => _$GroupFromJson(json);
  Map<String, dynamic> toJson() => _$GroupToJson(this);
}
