import 'package:flutter_test/flutter_test.dart';
import 'package:fair_share/domain/models/person.dart';
import 'package:fair_share/domain/models/item.dart';
import 'package:fair_share/domain/models/purchase.dart';
import 'package:fair_share/domain/models/payer.dart';
import 'package:fair_share/domain/models/group.dart';
import 'dart:convert';

void main() {
  group('JSON Serialization', () {
    test('Group to/from JSON', () {
      final person = Person(id: '1', name: 'Juan');
      final group = Group(
        id: 'g1',
        name: 'Friends',
        members: [person],
        purchases: [
          Purchase(
            id: 'p1',
            description: 'Lunch',
            date: DateTime(2023, 1, 1),
            items: [Item(id: 'i1', description: 'Pizza', price: 500)],
            payers: [Payer(personId: '1', amount: 500)],
            consumerIds: ['1'],
          )
        ],
      );

      final json = group.toJson();
      final fromJson = Group.fromJson(json);

      expect(fromJson.id, group.id);
      expect(fromJson.name, group.name);
      expect(fromJson.members.length, 1);
      expect(fromJson.members[0].name, 'Juan');
      expect(fromJson.purchases.length, 1);
      expect(fromJson.purchases[0].items[0].description, 'Pizza');
    });
  });
}
