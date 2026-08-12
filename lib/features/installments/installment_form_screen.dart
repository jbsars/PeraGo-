import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/id.dart';
import '../../data/models/account.dart';
import '../../data/models/installment.dart';
import '../../state/app_store.dart';
import '../../widgets/pickers.dart';

class InstallmentFormScreen extends StatefulWidget {
  const InstallmentFormScreen({super.key});

  @override
  State<InstallmentFormScreen> createState() => _InstallmentFormScreenState();
}

class _InstallmentFormScreenState extends State<InstallmentFormScreen> {
  Account? _card;
  final _titleCtrl = TextEditingController();
  final _totalCtrl = TextEditingController();
  final _downCtrl = TextEditingController(text: '0');
  final _countCtrl = TextEditingController(text: '12');
  DateTime _purchaseDate = DateTime.now();
  DateTime _firstDue = DateTime.now().add(const Duration(days: 30));
  bool _countsTowardSpending = true;

  void _save() {
    final store = context.read<AppStore>();
    if (_card == null) return;
    final total = double.tryParse(_totalCtrl.text) ?? 0;
    final down = double.tryParse(_downCtrl.text) ?? 0;
    final count = int.tryParse(_countCtrl.text) ?? 1;
    final financed = total - down;
    final monthly = count > 0 ? financed / count : financed;

    final plan = InstallmentPlan(
      id: newId(),
      cardAccountId: _card!.id,
      title: _titleCtrl.text.trim().isEmpty ? 'Installment' : _titleCtrl.text.trim(),
      total: total,
      downPayment: down,
      numberOfInstallments: count,
      monthlyPayment: monthly,
      purchaseDate: _purchaseDate,
      firstDueDate: _firstDue,
      countsTowardSpending: _countsTowardSpending,
    );
    for (var i = 0; i < count; i++) {
      plan.payments.add(InstallmentPayment(
        id: newId(),
        installmentNumber: i + 1,
        dueDate: DateTime(_firstDue.year, _firstDue.month + i, _firstDue.day),
        amount: monthly,
      ));
    }
    store.upsertInstallmentPlan(plan);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final cards = store.activeAccounts.where((a) => a.isCreditCard).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('New Installment Plan'), actions: [IconButton(icon: const Icon(Icons.check), onPressed: _save)]),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            title: Text(_card?.name ?? 'Choose credit card'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final a = await showAccountPicker(context, cards);
              if (a != null) setState(() => _card = a);
            },
          ),
          TextField(controller: _titleCtrl, decoration: const InputDecoration(labelText: 'Purchase title')),
          const SizedBox(height: 12),
          TextField(controller: _totalCtrl, decoration: const InputDecoration(labelText: 'Total amount'), keyboardType: TextInputType.number),
          const SizedBox(height: 12),
          TextField(controller: _downCtrl, decoration: const InputDecoration(labelText: 'Down payment'), keyboardType: TextInputType.number),
          const SizedBox(height: 12),
          TextField(controller: _countCtrl, decoration: const InputDecoration(labelText: 'Number of installments'), keyboardType: TextInputType.number),
          const SizedBox(height: 12),
          ListTile(
            title: Text('Purchase date: ${formatShort(_purchaseDate)}'),
            onTap: () async {
              final d = await showDatePicker(context: context, initialDate: _purchaseDate, firstDate: DateTime(2000), lastDate: DateTime(2100));
              if (d != null) setState(() => _purchaseDate = d);
            },
          ),
          ListTile(
            title: Text('First due date: ${formatShort(_firstDue)}'),
            onTap: () async {
              final d = await showDatePicker(context: context, initialDate: _firstDue, firstDate: DateTime(2000), lastDate: DateTime(2100));
              if (d != null) setState(() => _firstDue = d);
            },
          ),
          SwitchListTile(
            title: const Text('Counts toward spending & budgets'),
            value: _countsTowardSpending,
            onChanged: (v) => setState(() => _countsTowardSpending = v),
          ),
        ],
      ),
    );
  }

  String formatShort(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
