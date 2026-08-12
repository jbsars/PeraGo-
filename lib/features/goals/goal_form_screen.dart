import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../core/utils/id.dart';
import '../../data/models/goal.dart';
import '../../state/app_store.dart';

class GoalFormScreen extends StatefulWidget {
  final Goal? existing;
  const GoalFormScreen({super.key, this.existing});

  @override
  State<GoalFormScreen> createState() => _GoalFormScreenState();
}

class _GoalFormScreenState extends State<GoalFormScreen> {
  final _nameCtrl = TextEditingController();
  final _targetCtrl = TextEditingController();
  final _startingCtrl = TextEditingController(text: '0');
  final _notesCtrl = TextEditingController();
  String _currency = 'PHP';
  DateTime? _targetDate;
  bool _featured = false;

  @override
  void initState() {
    super.initState();
    final g = widget.existing;
    if (g != null) {
      _nameCtrl.text = g.name;
      _targetCtrl.text = g.targetAmount.toString();
      _startingCtrl.text = g.startingAmount.toString();
      _notesCtrl.text = g.notes ?? '';
      _currency = g.currency;
      _targetDate = g.targetDate;
      _featured = g.featuredOnHome;
    } else {
      _currency = context.read<AppStore>().data.settings.baseCurrency;
    }
  }

  void _save() {
    final store = context.read<AppStore>();
    final g = widget.existing ?? Goal(id: newId(), name: '', currency: _currency, targetAmount: 0);
    g.name = _nameCtrl.text.trim().isEmpty ? 'Goal' : _nameCtrl.text.trim();
    g.targetAmount = double.tryParse(_targetCtrl.text) ?? 0;
    g.startingAmount = double.tryParse(_startingCtrl.text) ?? 0;
    g.notes = _notesCtrl.text.isEmpty ? null : _notesCtrl.text;
    g.currency = _currency;
    g.targetDate = _targetDate;
    g.featuredOnHome = _featured;
    store.upsertGoal(g);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.existing == null ? 'New Goal' : 'Edit Goal'), actions: [IconButton(icon: const Icon(Icons.check), onPressed: _save)]),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Goal name')),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _currency,
            decoration: const InputDecoration(labelText: 'Currency'),
            items: kSupportedCurrencies.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: (v) => setState(() => _currency = v ?? _currency),
          ),
          const SizedBox(height: 12),
          TextField(controller: _targetCtrl, decoration: const InputDecoration(labelText: 'Target amount'), keyboardType: TextInputType.number),
          const SizedBox(height: 12),
          TextField(controller: _startingCtrl, decoration: const InputDecoration(labelText: 'Starting amount'), keyboardType: TextInputType.number),
          const SizedBox(height: 12),
          ListTile(
            title: Text(_targetDate == null ? 'Target date (optional)' : formatDate(_targetDate!)),
            trailing: const Icon(Icons.calendar_today),
            onTap: () async {
              final d = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime.now(), lastDate: DateTime(2100));
              if (d != null) setState(() => _targetDate = d);
            },
          ),
          SwitchListTile(
            title: const Text('Feature on Home'),
            value: _featured,
            onChanged: (v) => setState(() => _featured = v),
          ),
          TextField(controller: _notesCtrl, decoration: const InputDecoration(labelText: 'Notes'), maxLines: 3),
        ],
      ),
    );
  }
}
