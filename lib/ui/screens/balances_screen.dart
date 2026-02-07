import 'package:flutter/material.dart';
import '../../domain/models/group.dart';
import '../../domain/models/payment.dart';
import '../../logic/balance_calculator.dart';
import '../../logic/debt_optimizer.dart';
import '../../data/group_repository.dart';
import 'package:uuid/uuid.dart';

class BalancesScreen extends StatefulWidget {
  final Group group;
  const BalancesScreen({super.key, required this.group});

  @override
  State<BalancesScreen> createState() => _BalancesScreenState();
}

class _BalancesScreenState extends State<BalancesScreen> {
  final GroupRepository _repository = GroupRepository();
  late Group _currentGroup;
  late Map<String, int> _balances;
  late List<Transaction> _suggestions;

  @override
  void initState() {
    super.initState();
    _currentGroup = widget.group;
    _calculate();
  }

  void _calculate() {
    _balances = BalanceCalculator.calculateBalances(_currentGroup);
    _suggestions = DebtOptimizer.suggestPayments(_balances);
  }

  Future<void> _markAsPaid(Transaction tx) async {
    final newPayment = Payment(
      id: const Uuid().v4(),
      fromPersonId: tx.from,
      toPersonId: tx.to,
      amount: tx.amount,
      date: DateTime.now(),
    );

    final updatedPayments = List<Payment>.from(_currentGroup.payments)..add(newPayment);
    final updatedGroup = Group(
      id: _currentGroup.id,
      name: _currentGroup.name,
      members: _currentGroup.members,
      purchases: _currentGroup.purchases,
      payments: updatedPayments,
    );

    await _repository.saveGroup(updatedGroup);
    setState(() {
      _currentGroup = updatedGroup;
      _calculate();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saldar Deudas')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Balances actuales', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ..._currentGroup.members.map((m) {
              final b = _balances[m.id] ?? 0;
              return ListTile(
                title: Text(m.name),
                trailing: Text(
                  '\$$b',
                  style: TextStyle(color: b >= 0 ? Colors.green : Colors.red, fontWeight: FontWeight.bold),
                ),
              );
            }),
            const Divider(height: 40),
            const Text('Pagos sugeridos (mínimos)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            if (_suggestions.isEmpty)
              const Text('¡Todos están al día!')
            else
              ..._suggestions.map((tx) {
                final fromName = _currentGroup.members.firstWhere((m) => m.id == tx.from).name;
                final toName = _currentGroup.members.firstWhere((m) => m.id == tx.to).name;
                return Card(
                  child: ListTile(
                    title: Text('$fromName paga a $toName'),
                    subtitle: Text('\$${tx.amount}'),
                    trailing: ElevatedButton(
                      onPressed: () => _markAsPaid(tx),
                      child: const Text('Saldar'),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
