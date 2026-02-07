import '../domain/models/purchase.dart';
import '../domain/models/payer.dart';
import '../domain/models/payment.dart';
import '../domain/models/group.dart';
import 'package:collection/collection.dart';

class BalanceCalculator {
  /// Calculates the net balances for all members of the group.
  /// Balance = Total Paid - Total Consumed
  static Map<String, int> calculateBalances(Group group) {
    final Map<String, int> balances = {
      for (var person in group.members) person.id: 0
    };

    // Process Purchases
    for (var purchase in group.purchases) {
      final consumptionMap = calculatePurchaseConsumption(purchase);

      // Add paid amounts to balances
      for (var payer in purchase.payers) {
        balances[payer.personId] = (balances[payer.personId] ?? 0) + payer.amount;
      }

      // Subtract consumed amounts from balances
      consumptionMap.forEach((personId, consumedAmount) {
        balances[personId] = (balances[personId] ?? 0) - consumedAmount;
      });
    }

    // Process Payments
    for (var payment in group.payments) {
      balances[payment.fromPersonId] = (balances[payment.fromPersonId] ?? 0) + payment.amount;
      balances[payment.toPersonId] = (balances[payment.toPersonId] ?? 0) - payment.amount;
    }

    return balances;
  }

  /// Calculates how much each consumer owes for a single purchase, including rounding logic.
  static Map<String, int> calculatePurchaseConsumption(Purchase purchase) {
    if (purchase.consumerIds.isEmpty) return {};

    final total = purchase.totalAmount;
    final numConsumers = purchase.consumerIds.length;
    final baseAmount = total ~/ numConsumers;
    int remainder = total % numConsumers;

    final Map<String, int> consumption = {
      for (var id in purchase.consumerIds) id: baseAmount
    };

    if (remainder > 0) {
      // Logic: Assign remainder to consumers who are also payers, prioritized by amount paid.
      // 1. Get consumers who are payers.
      final consumerPayers = purchase.payers
          .where((p) => purchase.consumerIds.contains(p.personId))
          .toList();

      // 2. Sort them by amount paid (descending).
      consumerPayers.sort((a, b) => b.amount.compareTo(a.amount));

      List<String> priorityList;
      if (consumerPayers.isNotEmpty) {
        priorityList = consumerPayers.map((p) => p.personId).toList();
      } else {
        // Fallback: use all consumers in original order (or sorted for consistency)
        priorityList = List.from(purchase.consumerIds)..sort();
      }

      // 3. Distribute remainder pesos.
      int i = 0;
      while (remainder > 0) {
        final personId = priorityList[i % priorityList.length];
        consumption[personId] = (consumption[personId] ?? 0) + 1;
        remainder--;
        i++;
      }
    }

    return consumption;
  }
}
