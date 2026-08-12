import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/id.dart';
import '../../data/models/budget.dart';
import '../../data/models/category.dart';
import '../../data/models/enums.dart';
import '../../state/app_store.dart';
import '../../widgets/pickers.dart';

class BudgetFormScreen extends StatefulWidget {
  final Budget? existing;
  const BudgetFormScreen({super.key, this.existing});

  @override
  State<BudgetFormScreen> createState() => _BudgetFormScreenState();
}

class _BudgetFormScreenState extends State<BudgetFormScreen> {
  Category? _category;
  BudgetPeriod _period = BudgetPeriod.monthly;
  BudgetAmountType _amountType = BudgetAmountType.fixed;
  final _amountCtrl = TextEditingController();
  bool _rollover = false;
  int _monthlyStartDay = 1;
  int _biweeklyStartDay = 1;

  @override
  void initState() {
    super.initState();
    final b = widget.existing;
    if (b != null) {
      _period = b.period;
      _amountType = b.amountType;
      _amountCtrl.text = b.amount.toString();
      _rollover = b.rollover;
      _monthlyStartDay = b.monthlyStartDay ?? 1;
      _biweeklyStartDay = b.biweeklyStartDay ?? 1;
      _category = context.read<AppStore>().categoryById(b.categoryId);
    }
  }

  void _save() {
    final store = context.read<AppStore>();
    if (_category == null) return;
    final b = widget.existing ?? Budget(
      id: newId(),
      categoryId: _category!.id,
      period: _period,
      amountType: _amountType,
      amount: 0,
    );
    b.categoryId = _category!.id;
    b.period = _period;
    b.amountType = _amountType;
    b.amount = double.tryParse(_amountCtrl.text) ?? 0;
    b.rollover = _rollover;
    b.monthlyStartDay = _period == BudgetPeriod.monthly ? _monthlyStartDay : null;
    b.biweeklyStartDay = _period == BudgetPeriod.biweekly ? _biweeklyStartDay : null;
    store.upsertBudget(b);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'New Budget' : 'Edit Budget'),
        actions: [
          if (widget.existing != null)
            IconButton(icon: const Icon(Icons.delete_outline), onPressed: () {
              store.removeBudget(widget.existing!.id);
              Navigator.pop(context);
            }),
          IconButton(icon: const Icon(Icons.check), onPressed: _save),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            title: Text(_category?.name ?? 'Choose category'),
            leading: const Icon(Icons.category),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final pick = await showCategoryPicker(context, store, CategoryKind.expense);
              if (pick != null) setState(() => _category = pick.category);
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<BudgetPeriod>(
            initialValue: _period,
            decoration: const InputDecoration(labelText: 'Period'),
            items: BudgetPeriod.values.map((p) => DropdownMenuItem(value: p, child: Text(p.name))).toList(),
            onChanged: (v) => setState(() => _period = v ?? _period),
          ),
          if (_period == BudgetPeriod.monthly) ...[
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _monthlyStartDay,
              decoration: const InputDecoration(labelText: 'Cycle starts on day'),
              items: List.generate(28, (i) => i + 1).map((d) => DropdownMenuItem(value: d, child: Text('$d'))).toList(),
              onChanged: (v) => setState(() => _monthlyStartDay = v ?? 1),
            ),
          ],
          if (_period == BudgetPeriod.biweekly) ...[
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _biweeklyStartDay,
              decoration: const InputDecoration(labelText: 'Window anchor day'),
              items: List.generate(28, (i) => i + 1).map((d) => DropdownMenuItem(value: d, child: Text('$d'))).toList(),
              onChanged: (v) => setState(() => _biweeklyStartDay = v ?? 1),
            ),
          ],
          const SizedBox(height: 12),
          SegmentedButton<BudgetAmountType>(
            segments: const [
              ButtonSegment(value: BudgetAmountType.fixed, label: Text('Fixed amount')),
              ButtonSegment(value: BudgetAmountType.percentOfIncome, label: Text('% of income')),
            ],
            selected: {_amountType},
            onSelectionChanged: (s) => setState(() => _amountType = s.first),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amountCtrl,
            decoration: InputDecoration(labelText: _amountType == BudgetAmountType.fixed ? 'Amount' : 'Percent (%)'),
            keyboardType: TextInputType.number,
          ),
          if (_amountType == BudgetAmountType.fixed)
            SwitchListTile(
              title: const Text('Rollover unused amount'),
              value: _rollover,
              onChanged: (v) => setState(() => _rollover = v),
            ),
        ],
      ),
    );
  }
}
