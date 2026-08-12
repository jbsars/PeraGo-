import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../core/utils/id.dart';
import '../../data/models/debt.dart';
import '../../data/models/enums.dart';
import '../../state/app_store.dart';

class DebtFormScreen extends StatefulWidget {
  final DebtDirection direction;
  final DebtRecord? existing;
  const DebtFormScreen({super.key, required this.direction, this.existing});

  @override
  State<DebtFormScreen> createState() => _DebtFormScreenState();
}

class _DebtFormScreenState extends State<DebtFormScreen> {
  final _nameCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _currency = 'PHP';
  DateTime? _dueDate;
  ReceivableInterestType _interestType = ReceivableInterestType.none;
  final _interestRateCtrl = TextEditingController();
  final _termCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final d = widget.existing;
    if (d != null) {
      _nameCtrl.text = d.personName;
      _amountCtrl.text = d.originalAmount.toString();
      _notesCtrl.text = d.notes ?? '';
      _currency = d.currency;
      _dueDate = d.dueDate;
      _interestType = d.interestType;
      _interestRateCtrl.text = (d.interestRate ?? 0).toString();
      _termCtrl.text = (d.interestTermMonths ?? 0).toString();
    } else {
      _currency = context.read<AppStore>().data.settings.baseCurrency;
    }
  }

  void _save() {
    final store = context.read<AppStore>();
    final d = widget.existing ?? DebtRecord(id: newId(), direction: widget.direction, personName: '', currency: _currency, originalAmount: 0);
    d.personName = _nameCtrl.text.trim().isEmpty ? 'Unnamed' : _nameCtrl.text.trim();
    d.originalAmount = double.tryParse(_amountCtrl.text) ?? 0;
    d.currency = _currency;
    d.dueDate = _dueDate;
    d.notes = _notesCtrl.text.isEmpty ? null : _notesCtrl.text;
    if (widget.direction == DebtDirection.receivable) {
      d.interestType = _interestType;
      d.interestRate = double.tryParse(_interestRateCtrl.text);
      d.interestTermMonths = int.tryParse(_termCtrl.text);
    }
    store.upsertDebt(d);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isReceivable = widget.direction == DebtDirection.receivable;
    return Scaffold(
      appBar: AppBar(
        title: Text(isReceivable ? 'Money Owed To Me' : 'Debt'),
        actions: [IconButton(icon: const Icon(Icons.check), onPressed: _save)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Person / organization')),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _currency,
            decoration: const InputDecoration(labelText: 'Currency'),
            items: kSupportedCurrencies.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: (v) => setState(() => _currency = v ?? _currency),
          ),
          const SizedBox(height: 12),
          TextField(controller: _amountCtrl, decoration: const InputDecoration(labelText: 'Original amount'), keyboardType: TextInputType.number),
          const SizedBox(height: 12),
          ListTile(
            title: Text(_dueDate == null ? 'Due date (optional)' : formatDate(_dueDate!)),
            trailing: const Icon(Icons.calendar_today),
            onTap: () async {
              final d = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(2000), lastDate: DateTime(2100));
              if (d != null) setState(() => _dueDate = d);
            },
          ),
          if (isReceivable) ...[
            const SizedBox(height: 12),
            DropdownButtonFormField<ReceivableInterestType>(
              initialValue: _interestType,
              decoration: const InputDecoration(labelText: 'Interest'),
              items: ReceivableInterestType.values.map((t) => DropdownMenuItem(value: t, child: Text(t.name))).toList(),
              onChanged: (v) => setState(() => _interestType = v ?? _interestType),
            ),
            if (_interestType != ReceivableInterestType.none) ...[
              const SizedBox(height: 12),
              TextField(controller: _interestRateCtrl, decoration: const InputDecoration(labelText: 'Interest rate (%)'), keyboardType: TextInputType.number),
              if (_interestType == ReceivableInterestType.monthly) ...[
                const SizedBox(height: 12),
                TextField(controller: _termCtrl, decoration: const InputDecoration(labelText: 'Term (months)'), keyboardType: TextInputType.number),
              ],
            ],
          ],
          const SizedBox(height: 12),
          TextField(controller: _notesCtrl, decoration: const InputDecoration(labelText: 'Notes'), maxLines: 3),
        ],
      ),
    );
  }
}
