import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/id.dart';
import '../../data/models/account.dart';
import '../../data/models/category.dart';
import '../../data/models/enums.dart';
import '../../data/models/recurring.dart';
import '../../state/app_store.dart';
import '../../widgets/pickers.dart';

class PlannedFormScreen extends StatefulWidget {
  final PlannedItem? existing;
  const PlannedFormScreen({super.key, this.existing});

  @override
  State<PlannedFormScreen> createState() => _PlannedFormScreenState();
}

class _PlannedFormScreenState extends State<PlannedFormScreen> {
  RecurrenceKind _kind = RecurrenceKind.expense;
  final _nameCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  Account? _account;
  Category? _category;
  DateTime _date = DateTime.now().add(const Duration(days: 1));

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    if (p != null) {
      _kind = p.kind;
      _nameCtrl.text = p.name;
      _amountCtrl.text = p.amount.toString();
      _date = p.date;
      final store = context.read<AppStore>();
      _account = store.accountById(p.accountId);
      _category = store.categoryById(p.categoryId);
    }
  }

  void _save() {
    final store = context.read<AppStore>();
    if (_account == null) return;
    final item = widget.existing ?? PlannedItem(
      id: newId(), kind: _kind, name: '', amount: 0, currency: _account!.currency, date: _date,
    );
    item.kind = _kind;
    item.name = _nameCtrl.text.trim().isEmpty ? (_category?.name ?? 'Planned item') : _nameCtrl.text.trim();
    item.amount = double.tryParse(_amountCtrl.text) ?? 0;
    item.currency = _account!.currency;
    item.accountId = _account!.id;
    item.categoryId = _category?.id;
    item.date = _date;
    store.upsertPlannedItem(item);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    return Scaffold(
      appBar: AppBar(title: const Text('Planned item'), actions: [IconButton(icon: const Icon(Icons.check), onPressed: _save)]),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<RecurrenceKind>(
            segments: const [
              ButtonSegment(value: RecurrenceKind.expense, label: Text('Expense')),
              ButtonSegment(value: RecurrenceKind.income, label: Text('Income')),
            ],
            selected: {_kind},
            onSelectionChanged: (s) => setState(() => _kind = s.first),
          ),
          const SizedBox(height: 12),
          TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
          const SizedBox(height: 12),
          TextField(controller: _amountCtrl, decoration: const InputDecoration(labelText: 'Amount'), keyboardType: TextInputType.number),
          const SizedBox(height: 12),
          ListTile(
            title: Text(_account?.name ?? 'Choose account'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final a = await showAccountPicker(context, store.activeAccounts);
              if (a != null) setState(() => _account = a);
            },
          ),
          ListTile(
            title: Text(_category?.name ?? 'Choose category'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final pick = await showCategoryPicker(context, store, _kind == RecurrenceKind.expense ? CategoryKind.expense : CategoryKind.income);
              if (pick != null) setState(() => _category = pick.category);
            },
          ),
          ListTile(
            title: Text('Date: ${_date.toLocal()}'.split(' ')[0]),
            trailing: const Icon(Icons.calendar_today),
            onTap: () async {
              final d = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime(2000), lastDate: DateTime(2100));
              if (d != null) setState(() => _date = d);
            },
          ),
        ],
      ),
    );
  }
}
