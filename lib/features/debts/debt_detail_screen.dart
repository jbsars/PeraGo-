import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../core/utils/id.dart';
import '../../data/models/debt.dart';
import '../../data/models/enums.dart';
import '../../state/app_store.dart';
import '../../widgets/common.dart';
import '../../widgets/pickers.dart';
import 'debt_form_screen.dart';
import 'tarceipt_screen.dart';

class DebtDetailScreen extends StatelessWidget {
  final String debtId;
  const DebtDetailScreen({super.key, required this.debtId});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final debt = store.data.debts.where((d) => d.id == debtId).firstOrNull;
    if (debt == null) return const Scaffold(body: Center(child: Text('Not found')));
    final isReceivable = debt.direction == DebtDirection.receivable;

    return Scaffold(
      appBar: AppBar(
        title: Text(debt.personName),
        actions: [
          IconButton(icon: const Icon(Icons.receipt_long), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TarceiptScreen(debtId: debt.id)))),
          IconButton(icon: const Icon(Icons.edit), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DebtFormScreen(direction: debt.direction, existing: debt)))),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'close') { debt.closed = true; store.upsertDebt(debt); }
              if (v == 'reopen') { debt.closed = false; store.upsertDebt(debt); }
              if (v == 'offset') _offset(context, store, debt);
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: debt.closed ? 'reopen' : 'close', child: Text(debt.closed ? 'Reopen' : 'Close')),
              const PopupMenuItem(value: 'offset', child: Text('Offset against other balance')),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total ${isReceivable ? 'to collect' : 'owed'}: ${formatMoney(isReceivable ? debt.totalToCollect : debt.totalBorrowedOrAdvanced, debt.currency)}'),
                Text('${isReceivable ? 'Collected' : 'Paid'}: ${formatMoney(debt.totalPaidOrCollected, debt.currency)}'),
                Text('Outstanding: ${formatMoney(debt.outstandingBalance, debt.currency)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: debt.progress)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              FilledButton.icon(
                onPressed: () => _recordMovement(context, store, debt, isPayment: true),
                icon: Icon(isReceivable ? Icons.download : Icons.upload),
                label: Text(isReceivable ? 'Collect' : 'Pay'),
              ),
              OutlinedButton.icon(
                onPressed: () => _recordMovement(context, store, debt, isPayment: false),
                icon: const Icon(Icons.add),
                label: Text(isReceivable ? 'Add advance' : 'Add borrowing'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('History', style: TextStyle(fontWeight: FontWeight.bold)),
          ...debt.entries.reversed.map((e) => ListTile(
                leading: Icon(e.isBorrowingOrAdvance ? Icons.add_circle_outline : Icons.check_circle_outline, color: e.isBorrowingOrAdvance ? Colors.orange : Colors.green),
                title: Text(formatMoney(e.amount, debt.currency)),
                subtitle: Text('${formatDate(e.date)}${e.description != null ? ' · ${e.description}' : ''}${e.isOffset ? ' · Offset' : ''}'),
              )),
        ],
      ),
    );
  }

  Future<void> _recordMovement(BuildContext context, AppStore store, DebtRecord debt, {required bool isPayment}) async {
    final isReceivable = debt.direction == DebtDirection.receivable;
    final account = await showAccountPicker(context, store.activeAccounts, title: isPayment ? (isReceivable ? 'Collect into' : 'Pay from') : (isReceivable ? 'Advance from' : 'Deposited into'));
    if (account == null) return;
    final ctrl = TextEditingController();
    final amount = await showDialog<double>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Amount'),
        content: TextField(controller: ctrl, keyboardType: TextInputType.number, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, double.tryParse(ctrl.text)), child: const Text('Confirm')),
        ],
      ),
    );
    if (amount == null || amount <= 0) return;

    if (isPayment) {
      if (isReceivable) {
        await store.recordReceivableCollection(receivable: debt, toAccountId: account.id, amount: amount);
      } else {
        await store.recordDebtPayment(debt: debt, fromAccountId: account.id, amount: amount);
      }
    } else {
      debt.entries.add(DebtEntry(id: newId(), isBorrowingOrAdvance: true, date: DateTime.now(), amount: amount, accountId: account.id));
      await store.upsertDebt(debt);
    }
  }

  Future<void> _offset(BuildContext context, AppStore store, DebtRecord debt) async {
    final opposite = debt.direction == DebtDirection.debt ? DebtDirection.receivable : DebtDirection.debt;
    final candidates = store.data.debts.where((d) => d.direction == opposite && d.personName == debt.personName && !d.closed).toList();
    if (candidates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No opposite balance found for this person')));
      return;
    }
    final other = candidates.first;
    final amount = debt.outstandingBalance < other.outstandingBalance ? debt.outstandingBalance : other.outstandingBalance;
    if (amount <= 0) return;
    final entryA = DebtEntry(id: newId(), isBorrowingOrAdvance: false, date: DateTime.now(), amount: amount, isOffset: true, offsetWithId: other.id, description: 'Offset');
    final entryB = DebtEntry(id: newId(), isBorrowingOrAdvance: false, date: DateTime.now(), amount: amount, isOffset: true, offsetWithId: debt.id, description: 'Offset');
    debt.entries.add(entryA);
    other.entries.add(entryB);
    await store.upsertDebt(debt);
    await store.upsertDebt(other);
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
