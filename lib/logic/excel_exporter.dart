import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../domain/models/group.dart';
import 'balance_calculator.dart';
import 'package:intl/intl.dart';

class ExcelExporter {
  static Future<void> exportAndShare(Group group) async {
    final excel = Excel.createExcel();

    // Remove default sheet
    excel.rename('Sheet1', 'Personas');

    // 1. Personas
    Sheet personasSheet = excel['Personas'];
    personasSheet.appendRow([TextCellValue('Nombre')]);
    for (var person in group.members) {
      personasSheet.appendRow([TextCellValue(person.name)]);
    }

    // 2. Compras
    Sheet comprasSheet = excel['Compras'];
    comprasSheet.appendRow([
      TextCellValue('ID'),
      TextCellValue('Descripción'),
      TextCellValue('Total'),
      TextCellValue('Fecha')
    ]);
    final dateFormat = DateFormat('yyyy-MM-dd HH:mm');
    for (var purchase in group.purchases) {
      comprasSheet.appendRow([
        TextCellValue(purchase.id),
        TextCellValue(purchase.description),
        IntCellValue(purchase.totalAmount),
        TextCellValue(dateFormat.format(purchase.date)),
      ]);
    }

    // 3. Ítems
    Sheet itemsSheet = excel['Ítems'];
    itemsSheet.appendRow([
      TextCellValue('CompraID'),
      TextCellValue('Descripción'),
      TextCellValue('Monto')
    ]);
    for (var purchase in group.purchases) {
      for (var item in purchase.items) {
        itemsSheet.appendRow([
          TextCellValue(purchase.id),
          TextCellValue(item.description),
          IntCellValue(item.price)
        ]);
      }
    }

    // 4. Pagadores
    Sheet pagadoresSheet = excel['Pagadores'];
    pagadoresSheet.appendRow([
      TextCellValue('CompraID'),
      TextCellValue('Persona'),
      TextCellValue('Monto')
    ]);
    for (var purchase in group.purchases) {
      for (var payer in purchase.payers) {
        final personName = group.members.firstWhere((m) => m.id == payer.personId).name;
        pagadoresSheet.appendRow([
          TextCellValue(purchase.id),
          TextCellValue(personName),
          IntCellValue(payer.amount)
        ]);
      }
    }

    // 5. Consumidores
    Sheet consumidoresSheet = excel['Consumidores'];
    consumidoresSheet.appendRow([
      TextCellValue('CompraID'),
      TextCellValue('Persona')
    ]);
    for (var purchase in group.purchases) {
      for (var consumerId in purchase.consumerIds) {
        final personName = group.members.firstWhere((m) => m.id == consumerId).name;
        consumidoresSheet.appendRow([
          TextCellValue(purchase.id),
          TextCellValue(personName)
        ]);
      }
    }

    // 6. Pagos (Transferencias)
    Sheet pagosSheet = excel['Pagos'];
    pagosSheet.appendRow([
      TextCellValue('De'),
      TextCellValue('A'),
      TextCellValue('Monto'),
      TextCellValue('Fecha')
    ]);
    for (var payment in group.payments) {
      final fromName = group.members.firstWhere((m) => m.id == payment.fromPersonId).name;
      final toName = group.members.firstWhere((m) => m.id == payment.toPersonId).name;
      pagosSheet.appendRow([
        TextCellValue(fromName),
        TextCellValue(toName),
        IntCellValue(payment.amount),
        TextCellValue(dateFormat.format(payment.date)),
      ]);
    }

    // 7. Balances Finales
    Sheet balancesSheet = excel['Balances'];
    balancesSheet.appendRow([
      TextCellValue('Persona'),
      TextCellValue('Balance Final')
    ]);
    final balances = BalanceCalculator.calculateBalances(group);
    for (var person in group.members) {
      balancesSheet.appendRow([
        TextCellValue(person.name),
        IntCellValue(balances[person.id] ?? 0)
      ]);
    }

    // Save and Share
    final bytes = excel.encode();
    if (bytes != null) {
      final directory = await getTemporaryDirectory();
      final filePath = '${directory.path}/Resumen_${group.name}.xlsx';
      final file = File(filePath);
      await file.writeAsBytes(bytes);

      await Share.shareXFiles([XFile(filePath)], text: 'Resumen de gastos del grupo ${group.name}');
    }
  }
}
