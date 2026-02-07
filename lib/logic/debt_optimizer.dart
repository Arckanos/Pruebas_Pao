import 'dart:math';

class Transaction {
  final String from;
  final String to;
  final int amount;

  Transaction({required this.from, required this.to, required this.amount});

  @override
  String toString() => '$from paga a $to: \$$amount';
}

class DebtOptimizer {
  /// Suggests a minimum set of payments to settle all debts.
  static List<Transaction> suggestPayments(Map<String, int> balances) {
    // Separate creditors and debtors
    List<MapEntry<String, int>> creditors = [];
    List<MapEntry<String, int>> debtors = [];

    balances.forEach((id, balance) {
      if (balance > 0) {
        creditors.add(MapEntry(id, balance));
      } else if (balance < 0) {
        debtors.add(MapEntry(id, -balance)); // Use positive value for debt
      }
    });

    // Sort to apply greedy approach (optional but often helps in simple cases)
    creditors.sort((a, b) => b.value.compareTo(a.value));
    debtors.sort((a, b) => b.value.compareTo(a.value));

    List<Transaction> transactions = [];

    int creditorIdx = 0;
    int debtorIdx = 0;

    while (creditorIdx < creditors.length && debtorIdx < debtors.length) {
      final creditor = creditors[creditorIdx];
      final debtor = debtors[debtorIdx];

      final amount = min(creditor.value, debtor.value);

      if (amount > 0) {
        transactions.add(Transaction(
          from: debtor.key,
          to: creditor.key,
          amount: amount,
        ));
      }

      // Update remaining amounts
      creditors[creditorIdx] = MapEntry(creditor.key, creditor.value - amount);
      debtors[debtorIdx] = MapEntry(debtor.key, debtor.value - amount);

      if (creditors[creditorIdx].value == 0) {
        creditorIdx++;
      }
      if (debtors[debtorIdx].value == 0) {
        debtorIdx++;
      }
    }

    return transactions;
  }
}
