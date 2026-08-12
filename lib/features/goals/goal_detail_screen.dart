import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../state/app_store.dart';
import '../../widgets/pickers.dart';
import 'goal_form_screen.dart';

class GoalDetailScreen extends StatelessWidget {
  final String goalId;
  const GoalDetailScreen({super.key, required this.goalId});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final goal = store.data.goals.where((g) => g.id == goalId).firstOrNull;
    if (goal == null) return const Scaffold(body: Center(child: Text('Not found')));

    return Scaffold(
      appBar: AppBar(
        title: Text(goal.name),
        actions: [
          IconButton(icon: const Icon(Icons.edit), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => GoalFormScreen(existing: goal)))),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Column(
              children: [
                Text(formatMoney(goal.currentAmount, goal.currency), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                Text('of ${formatMoney(goal.targetAmount, goal.currency)}', style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 12),
                ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: goal.progress, minHeight: 10)),
                const SizedBox(height: 8),
                Text('${(goal.progress * 100).toStringAsFixed(0)}% complete · ${formatMoney(goal.remaining, goal.currency)} remaining'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              FilledButton.icon(
                onPressed: () => _move(context, store, goal, deposit: true),
                icon: const Icon(Icons.add),
                label: const Text('Deposit'),
              ),
              OutlinedButton.icon(
                onPressed: () => _move(context, store, goal, deposit: false),
                icon: const Icon(Icons.remove),
                label: const Text('Withdraw'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('History', style: TextStyle(fontWeight: FontWeight.bold)),
          ...goal.movements.reversed.map((m) => ListTile(
                leading: Icon(m.amount >= 0 ? Icons.add_circle_outline : Icons.remove_circle_outline, color: m.amount >= 0 ? Colors.green : Colors.redAccent),
                title: Text(formatMoney(m.amount.abs(), goal.currency)),
                subtitle: Text(formatDate(m.date)),
              )),
        ],
      ),
    );
  }

  Future<void> _move(BuildContext context, AppStore store, dynamic goal, {required bool deposit}) async {
    final account = await showAccountPicker(context, store.activeAccounts, title: deposit ? 'From account' : 'To account');
    if (account == null) return;
    final ctrl = TextEditingController();
    final amount = await showDialog<double>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(deposit ? 'Deposit amount' : 'Withdraw amount'),
        content: TextField(controller: ctrl, keyboardType: TextInputType.number, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, double.tryParse(ctrl.text)), child: const Text('Confirm')),
        ],
      ),
    );
    if (amount == null || amount <= 0) return;
    if (deposit) {
      await store.depositToGoal(goal: goal, fromAccountId: account.id, amount: amount);
    } else {
      await store.withdrawFromGoal(goal: goal, toAccountId: account.id, amount: amount);
    }
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
