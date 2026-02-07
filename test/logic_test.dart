import 'package:flutter_test/flutter_test.dart';
import 'package:fair_share/domain/models/person.dart';
import 'package:fair_share/domain/models/item.dart';
import 'package:fair_share/domain/models/purchase.dart';
import 'package:fair_share/domain/models/payer.dart';
import 'package:fair_share/domain/models/group.dart';
import 'package:fair_share/logic/balance_calculator.dart';
import 'package:fair_share/logic/debt_optimizer.dart';

void main() {
  group('BalanceCalculator', () {
    test('calculatePurchaseConsumption - equal division without remainder', () {
      final purchase = Purchase(
        id: '1',
        description: 'Test',
        date: DateTime.now(),
        items: [Item(id: 'i1', description: 'Item 1', price: 90)],
        payers: [Payer(personId: 'A', amount: 90)],
        consumerIds: ['A', 'B', 'C'],
      );

      final consumption = BalanceCalculator.calculatePurchaseConsumption(purchase);
      expect(consumption['A'], 30);
      expect(consumption['B'], 30);
      expect(consumption['C'], 30);
    });

    test('calculatePurchaseConsumption - with remainder, payer is consumer', () {
      final purchase = Purchase(
        id: '1',
        description: 'Test',
        date: DateTime.now(),
        items: [Item(id: 'i1', description: 'Item 1', price: 100)],
        payers: [Payer(personId: 'A', amount: 100)],
        consumerIds: ['A', 'B', 'C'],
      );

      final consumption = BalanceCalculator.calculatePurchaseConsumption(purchase);
      // Total 100, 3 consumers. 100 ~/ 3 = 33. Remainder = 1.
      // A is payer and consumer, so A gets the extra 1.
      expect(consumption['A'], 34);
      expect(consumption['B'], 33);
      expect(consumption['C'], 33);
    });

    test('calculatePurchaseConsumption - with remainder, multiple payers who are consumers', () {
      final purchase = Purchase(
        id: '1',
        description: 'Test',
        date: DateTime.now(),
        items: [Item(id: 'i1', description: 'Item 1', price: 100)],
        payers: [
          Payer(personId: 'A', amount: 40),
          Payer(personId: 'B', amount: 60),
        ],
        consumerIds: ['A', 'B', 'C'],
      );

      final consumption = BalanceCalculator.calculatePurchaseConsumption(purchase);
      // B paid more (60 > 40), so B gets the extra 1.
      expect(consumption['A'], 33);
      expect(consumption['B'], 34);
      expect(consumption['C'], 33);
    });

    test('calculatePurchaseConsumption - with remainder, payer is NOT consumer', () {
      final purchase = Purchase(
        id: '1',
        description: 'Test',
        date: DateTime.now(),
        items: [Item(id: 'i1', description: 'Item 1', price: 100)],
        payers: [Payer(personId: 'D', amount: 100)],
        consumerIds: ['A', 'B', 'C'],
      );

      final consumption = BalanceCalculator.calculatePurchaseConsumption(purchase);
      // D is not a consumer. Fallback to sorted consumer list (A, B, C).
      // A is first.
      expect(consumption['A'], 34);
      expect(consumption['B'], 33);
      expect(consumption['C'], 33);
    });

    test('calculateBalances - integrated test', () {
      final members = [
        Person(id: 'A', name: 'Alice'),
        Person(id: 'B', name: 'Bob'),
        Person(id: 'C', name: 'Charlie'),
      ];

      final group = Group(
        id: 'g1',
        name: 'Group 1',
        members: members,
        purchases: [
          Purchase(
            id: 'p1',
            description: 'Lunch',
            date: DateTime.now(),
            items: [Item(id: 'i1', description: 'Food', price: 300)],
            payers: [Payer(personId: 'A', amount: 300)],
            consumerIds: ['A', 'B', 'C'],
          ),
        ],
      );

      final balances = BalanceCalculator.calculateBalances(group);
      // Each consumes 100. A paid 300.
      // A: 300 - 100 = 200
      // B: 0 - 100 = -100
      // C: 0 - 100 = -100
      expect(balances['A'], 200);
      expect(balances['B'], -100);
      expect(balances['C'], -100);
    });
  });

  group('DebtOptimizer', () {
    test('suggestPayments - simple case', () {
      final balances = {
        'A': 200,
        'B': -100,
        'C': -100,
      };

      final transactions = DebtOptimizer.suggestPayments(balances);
      expect(transactions.length, 2);
      expect(transactions.any((t) => t.from == 'B' && t.to == 'A' && t.amount == 100), isTrue);
      expect(transactions.any((t) => t.from == 'C' && t.to == 'A' && t.amount == 100), isTrue);
    });

    test('suggestPayments - optimization case', () {
      // A -> B (10), B -> C (10)  => A -> C (10)
      // Net balances: A: -10, B: 0, C: 10
      final balances = {
        'A': -10,
        'B': 0,
        'C': 10,
      };

      final transactions = DebtOptimizer.suggestPayments(balances);
      expect(transactions.length, 1);
      expect(transactions[0].from, 'A');
      expect(transactions[0].to, 'C');
      expect(transactions[0].amount, 10);
    });
  });
}
