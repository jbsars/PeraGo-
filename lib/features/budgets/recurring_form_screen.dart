import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/id.dart';
import '../../data/models/account.dart';
import '../../data/models/category.dart';
import '../../data/models/enums.dart';
import '../../data/models/recurring.dart';
import '../../state/app_store.dart';
import '../../widgets/pickers.dart';

class RecurringFormScreen extends StatefulWidget {
  final RecurringSchedule? existing;
  const RecurringFormScreen({super.key, this.existing});

  @override
  State<RecurringFormScreen> createState() => _RecurringFormScreenState();
}

class _RecurringFormScreenState extends State<RecurringFormScreen> {
  RecurrenceKind _kind = RecurrenceKind.expense;
  RecurrenceFrequency _frequency = RecurrenceFrequency.monthly;
  final _nameCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  Account? _account;
  Category? _category;
  DateTime _startDate = DateTime.now();
  bool _autoProcess = true;
  String _stopMode = 'never';
  DateTime? _stopDate;
  final _stopCountCtrl = TextEditingController();
  final _stopTotalCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final s = widget.existing;
    if (s != null) {
      _kind = s.kind;
      _frequency = s.frequency;
      _nameCtrl.text = s.name;
      _amountCtrl.text = s.amount.toString();
      _startDate = s.startDate;
      _autoProcess = s.autoProcess;
      final store = context.read<AppStore>();
      _account = store.accountById(s.accountId);
      _category = store.categoryById(s.categoryId);
      if (s.stopDate != null) { _stopMode = 'date'; _stopDate = s.stopDate; }
      if (s.stopAfterCount != null) { _stopMode = 'count'; _stopCountCtrl.text = s.stopAfterCount.toString(); }
      if (s.stopAfterTotalAmount != null) { _stopMode = 'total'; _stopTotalCtrl.text = s.stopAfterTotalAmount.toString(); }
    }
  }

  void _save() {
    final store = context.read<AppStore>();
    if (_account == null) return;
    final s = widget.existing ?? RecurringSchedule(
      id: newId(), kind: _kind, frequency: _frequency, name: '', amount: 0, currency: _account!.currency, startDate: _startDate,
    );
    s.kind = _kind;
    s.frequency = _frequency;
    s.name = _nameCtrl.text.trim().isEmpty ? (_category?.name ?? 'Recurring') : _nameCtrl.text.trim();
    s.amount = double.tryParse(_amountCtrl.text) ?? 0;
    s.currency = _account!.currency;
    s.accountId = _account!.id;
    s.categoryId = _category?.id;
    s.startDate = _startDate;
    s.autoProcess = _autoProcess;
    s.stopDate = _stopMode == 'date' ? _stopDate : null;
    s.stopAfterCount = _stopMode == 'count' ? int.tryParse(_stopCountCtrl.text) : null;
    s.stopAfterTotalAmount = _stopMode == 'total' ? double.tryParse(_stopTotalCtrl.text) : null;
    store.upsertRecurring(s);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recurring schedule'),
        actions: [
          if (widget.existing != null)
            IconButton(icon: const Icon(Icons.stop_circle_outlined), onPressed: () {
              store.stopRecurring(widget.existing!.id);
              Navigator.pop(context);
            }),
          IconButton(icon: const Icon(Icons.check), onPressed: _save),
        ],
      ),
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
          DropdownButtonFormField<RecurrenceFrequency>(
            initialValue: _frequency,
            decoration: const InputDecoration(labelText: 'Frequency'),
            items: RecurrenceFrequency.values.map((f) => DropdownMenuItem(value: f, child: Text(f.name))).toList(),
            onChanged: (v) => setState(() => _frequency = v ?? _frequency),
          ),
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
            title: Text('Start date: ${_startDate.toLocal()}'.split(' ')[0]),
            trailing: const Icon(Icons.calendar_today),
            onTap: () async {
              final d = await showDatePicker(context: context, initialDate: _startDate, firstDate: DateTime(2000), lastDate: DateTime(2100));
              if (d != null) setState(() => _startDate = d);
            },
          ),
          SwitchListTile(
            title: const Text('Process automatically'),
            value: _autoProcess,
            onChanged: (v) => setState(() => _autoProcess = v),
          ),
          const Padding(padding: EdgeInsets.only(top: 12, bottom: 4), child: Text('Stop condition', style: TextStyle(fontWeight: FontWeight.bold))),
          Column(children: [
            RadioListTile<String>(value: 'never', groupValue: _stopMode, title: const Text('Never'), onChanged: (v) => setState(() => _stopMode = v!)),
            RadioListTile<String>(value: 'date', groupValue: _stopMode, title: const Text('On a date'), onChanged: (v) => setState(() => _stopMode = v!)),
            RadioListTile<String>(value: 'count', groupValue: _stopMode, title: const Text('After N payments'), onChanged: (v) => setState(() => _stopMode = v!)),
            RadioListTile<String>(value: 'total', groupValue: _stopMode, title: const Text('After total amount'), onChanged: (v) => setState(() => _stopMode = v!)),
          ]),
          if (_stopMode == 'date')
            ListTile(
              title: Text(_stopDate == null ? 'Choose stop date' : '${_stopDate!.toLocal()}'.split(' ')[0]),
              onTap: () async {
                final d = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(2000), lastDate: DateTime(2100));
                if (d != null) setState(() => _stopDate = d);
              },
            ),
          if (_stopMode == 'count')
            TextField(controller: _stopCountCtrl, decoration: const InputDecoration(labelText: 'Number of payments'), keyboardType: TextInputType.number),
          if (_stopMode == 'total')
            TextField(controller: _stopTotalCtrl, decoration: const InputDecoration(labelText: 'Total amount'), keyboardType: TextInputType.number),
        ],
      ),
    );
  }
}
