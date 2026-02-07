import 'package:flutter/material.dart';
import '../../domain/models/group.dart';
import '../../domain/models/payment.dart';
import '../../data/group_repository.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';

class PaymentHistoryScreen extends StatefulWidget {
  final Group group;
  const PaymentHistoryScreen({super.key, required this.group});

  @override
  State<PaymentHistoryScreen> createState() => _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> {
  final GroupRepository _repository = GroupRepository();
  late Group _currentGroup;

  @override
  void initState() {
    super.initState();
    _currentGroup = widget.group;
  }

  Future<void> _addManualPayment() async {
    String? fromId;
    String? toId;
    final amountController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Registrar Pago'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'De (quién paga)'),
                items: _currentGroup.members.map((m) => DropdownMenuItem(value: m.id, child: Text(m.name))).toList(),
                onChanged: (val) => setDialogState(() => fromId = val),
              ),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'A (quién recibe)'),
                items: _currentGroup.members.map((m) => DropdownMenuItem(value: m.id, child: Text(m.name))).toList(),
                onChanged: (val) => setDialogState(() => toId = val),
              ),
              TextField(
                controller: amountController,
                decoration: const InputDecoration(labelText: 'Monto (\$)'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () {
                if (fromId != null && toId != null && fromId != toId && amountController.text.isNotEmpty) {
                  Navigator.pop(context, true);
                }
              },
              child: const Text('Registrar'),
            ),
          ],
        ),
      ),
    );

    if (fromId != null && toId != null && amountController.text.isNotEmpty) {
      final newPayment = Payment(
        id: const Uuid().v4(),
        fromPersonId: fromId!,
        toPersonId: toId!,
        amount: int.parse(amountController.text),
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
      setState(() => _currentGroup = updatedGroup);
    }
  }

  Future<void> _deletePayment(String paymentId) async {
    final updatedPayments = List<Payment>.from(_currentGroup.payments)..removeWhere((p) => p.id == paymentId);
    final updatedGroup = Group(
      id: _currentGroup.id,
      name: _currentGroup.name,
      members: _currentGroup.members,
      purchases: _currentGroup.purchases,
      payments: updatedPayments,
    );
    await _repository.saveGroup(updatedGroup);
    setState(() => _currentGroup = updatedGroup);
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
    return Scaffold(
      appBar: AppBar(title: const Text('Historial de Pagos')),
      body: _currentGroup.payments.isEmpty
          ? const Center(child: Text('No hay pagos registrados.'))
          : ListView.builder(
              itemCount: _currentGroup.payments.length,
              itemBuilder: (context, index) {
                final payment = _currentGroup.payments.reversed.toList()[index];
                final fromName = _currentGroup.members.firstWhere((m) => m.id == payment.fromPersonId).name;
                final toName = _currentGroup.members.firstWhere((m) => m.id == payment.toPersonId).name;
                return ListTile(
                  title: Text('$fromName -> $toName'),
                  subtitle: Text('\$${payment.amount} - ${dateFormat.format(payment.date)}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _deletePayment(payment.id),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addManualPayment,
        child: const Icon(Icons.add),
      ),
    );
  }
}
