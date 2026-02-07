import 'package:flutter/material.dart';
import '../../domain/models/group.dart';
import '../../data/group_repository.dart';
import '../../logic/balance_calculator.dart';
import '../../logic/excel_exporter.dart';
import 'purchase_edit_screen.dart';
import 'balances_screen.dart';
import 'payment_history_screen.dart';

class GroupDetailScreen extends StatefulWidget {
  final String groupId;
  const GroupDetailScreen({super.key, required this.groupId});

  @override
  State<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen> {
  final GroupRepository _repository = GroupRepository();
  Group? _group;
  Map<String, int> _balances = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  Future<void> _refreshData() async {
    setState(() => _isLoading = true);
    final group = await _repository.getGroup(widget.groupId);
    if (group != null) {
      final balances = BalanceCalculator.calculateBalances(group);
      setState(() {
        _group = group;
        _balances = balances;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_group == null) return const Scaffold(body: Center(child: Text('Grupo no encontrado')));

    return Scaffold(
      appBar: AppBar(
        title: Text(_group!.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download),
            onPressed: () => ExcelExporter.exportAndShare(_group!),
            tooltip: 'Exportar a Excel',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildBalanceSummary(),
            const Divider(),
            _buildActionButtons(),
            const Divider(),
            _buildRecentPurchases(),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Resumen de Balances', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ..._group!.members.map((member) {
            final balance = _balances[member.id] ?? 0;
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(member.name),
                Text(
                  '${balance >= 0 ? "+" : ""}\$${balance}',
                  style: TextStyle(
                    color: balance >= 0 ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 10,
        children: [
          ElevatedButton.icon(
            icon: const Icon(Icons.shopping_cart),
            label: const Text('Nueva Compra'),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => PurchaseEditScreen(group: _group!)),
              );
              _refreshData();
            },
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.calculate),
            label: const Text('Saldar Deudas'),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => BalancesScreen(group: _group!)),
              );
              _refreshData();
            },
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.history),
            label: const Text('Pagos'),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => PaymentHistoryScreen(group: _group!)),
              );
              _refreshData();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRecentPurchases() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text('Compras Recientes', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        if (_group!.purchases.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('No hay compras registradas.'),
          ),
        ..._group!.purchases.reversed.map((purchase) => ListTile(
          title: Text(purchase.description),
          subtitle: Text('\$${purchase.totalAmount}'),
          trailing: const Icon(Icons.edit),
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => PurchaseEditScreen(group: _group!, purchase: purchase)),
            );
            _refreshData();
          },
        )),
      ],
    );
  }
}
