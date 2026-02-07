import 'package:flutter/material.dart';
import '../../domain/models/group.dart';
import '../../domain/models/purchase.dart';
import '../../domain/models/item.dart';
import '../../domain/models/payer.dart';
import '../../data/group_repository.dart';
import 'package:uuid/uuid.dart';

class PurchaseEditScreen extends StatefulWidget {
  final Group group;
  final Purchase? purchase;

  const PurchaseEditScreen({super.key, required this.group, this.purchase});

  @override
  State<PurchaseEditScreen> createState() => _PurchaseEditScreenState();
}

class _PurchaseEditScreenState extends State<PurchaseEditScreen> {
  final GroupRepository _repository = GroupRepository();
  final _descriptionController = TextEditingController();

  List<Item> _items = [];
  Map<String, int> _payerAmounts = {}; // personId -> amount
  List<String> _consumerIds = [];

  @override
  void initState() {
    super.initState();
    if (widget.purchase != null) {
      _descriptionController.text = widget.purchase!.description;
      _items = List.from(widget.purchase!.items);
      for (var p in widget.purchase!.payers) {
        _payerAmounts[p.personId] = p.amount;
      }
      _consumerIds = List.from(widget.purchase!.consumerIds);
    } else {
      _consumerIds = widget.group.members.map((m) => m.id).toList();
    }
  }

  int get _totalAmount => _items.fold(0, (sum, item) => sum + item.price);
  int get _totalPaid => _payerAmounts.values.fold(0, (sum, amount) => sum + amount);

  void _addItem() {
    final descController = TextEditingController();
    final priceController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Agregar Ítem'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: descController, decoration: const InputDecoration(labelText: 'Descripción')),
            TextField(
              controller: priceController,
              decoration: const InputDecoration(labelText: 'Precio (Pesos)'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              final price = int.tryParse(priceController.text);
              if (descController.text.isNotEmpty && price != null) {
                setState(() {
                  _items.add(Item(id: const Uuid().v4(), description: descController.text, price: price));
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Agregar'),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (_descriptionController.text.isEmpty || _items.isEmpty || _consumerIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Faltan datos')));
      return;
    }

    if (_totalAmount != _totalPaid) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('El total de ítems (\$$_totalAmount) no coincide con lo pagado (\$$_totalPaid)')),
      );
      return;
    }

    final newPurchase = Purchase(
      id: widget.purchase?.id ?? const Uuid().v4(),
      description: _descriptionController.text,
      date: widget.purchase?.date ?? DateTime.now(),
      items: _items,
      payers: _payerAmounts.entries
          .where((e) => e.value > 0)
          .map((e) => Payer(personId: e.key, amount: e.value))
          .toList(),
      consumerIds: _consumerIds,
    );

    List<Purchase> purchases = List.from(widget.group.purchases);
    if (widget.purchase != null) {
      final index = purchases.indexWhere((p) => p.id == widget.purchase!.id);
      purchases[index] = newPurchase;
    } else {
      purchases.add(newPurchase);
    }

    final updatedGroup = Group(
      id: widget.group.id,
      name: widget.group.name,
      members: widget.group.members,
      purchases: purchases,
      payments: widget.group.payments,
    );

    await _repository.saveGroup(updatedGroup);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.purchase == null ? 'Nueva Compra' : 'Editar Compra'),
        actions: [
          if (widget.purchase != null)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Eliminar compra'),
                    content: const Text('¿Estás seguro?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('No')),
                      TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Sí')),
                    ],
                  ),
                );
                if (confirm == true) {
                  final purchases = List<Purchase>.from(widget.group.purchases)..removeWhere((p) => p.id == widget.purchase!.id);
                  final updatedGroup = Group(
                    id: widget.group.id,
                    name: widget.group.name,
                    members: widget.group.members,
                    purchases: purchases,
                    payments: widget.group.payments,
                  );
                  await _repository.saveGroup(updatedGroup);
                  Navigator.pop(context);
                }
              },
            ),
          IconButton(onPressed: _save, icon: const Icon(Icons.save)),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'Descripción de la compra'),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Ítems', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                IconButton(onPressed: _addItem, icon: const Icon(Icons.add_circle)),
              ],
            ),
            ..._items.map((item) => ListTile(
              title: Text(item.description),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('\$${item.price}'),
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: () => setState(() => _items.remove(item)),
                  ),
                ],
              ),
            )),
            Text('Total Items: \$$_totalAmount', style: const TextStyle(fontWeight: FontWeight.bold)),
            const Divider(height: 40),
            const Text('¿Quién pagó?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ...widget.group.members.map((member) {
              return Row(
                children: [
                  Expanded(child: Text(member.name)),
                  SizedBox(
                    width: 100,
                    child: TextField(
                      decoration: const InputDecoration(prefixText: '\$'),
                      keyboardType: TextInputType.number,
                      controller: TextEditingController(text: _payerAmounts[member.id]?.toString() ?? '0')
                        ..selection = TextSelection.collapsed(offset: (_payerAmounts[member.id]?.toString() ?? '0').length),
                      onChanged: (val) {
                        setState(() {
                          _payerAmounts[member.id] = int.tryParse(val) ?? 0;
                        });
                      },
                    ),
                  ),
                ],
              );
            }),
            Text('Total Pagado: \$$_totalPaid',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: _totalAmount == _totalPaid ? Colors.green : Colors.red,
              ),
            ),
            const Divider(height: 40),
            const Text('¿Quién consumió?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ...widget.group.members.map((member) {
              return CheckboxListTile(
                title: Text(member.name),
                value: _consumerIds.contains(member.id),
                onChanged: (val) {
                  setState(() {
                    if (val == true) {
                      _consumerIds.add(member.id);
                    } else {
                      _consumerIds.remove(member.id);
                    }
                  });
                },
              );
            }),
          ],
        ),
      ),
    );
  }
}
