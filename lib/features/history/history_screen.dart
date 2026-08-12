import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/enums.dart';
import '../../data/models/transaction.dart';
import '../../state/app_store.dart';
import '../../widgets/common.dart';
import '../transactions/transaction_detail_screen.dart';
import 'calendar_screen.dart';
import 'recently_deleted_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _query = '';
  DateTimeRange? _range;
  final Set<TxType> _typeFilter = {};
  String? _accountFilter;
  String? _categoryFilter;
  final Set<String> _selected = {};
  bool _selectMode = false;

  List<Tx> _filtered(AppStore store) {
    var list = store.liveTransactions;
    if (_range != null) {
      list = list.where((t) => !t.date.isBefore(_range!.start) && !t.date.isAfter(_range!.end)).toList();
    }
    if (_typeFilter.isNotEmpty) {
      list = list.where((t) => _typeFilter.contains(t.type)).toList();
    }
    if (_accountFilter != null) {
      list = list.where((t) => t.accountId == _accountFilter || t.toAccountId == _accountFilter).toList();
    }
    if (_categoryFilter != null) {
      list = list.where((t) => t.categoryId == _categoryFilter || t.splits.any((s) => s.categoryId == _categoryFilter)).toList();
    }
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      list = list.where((t) {
        final cat = store.categoryById(t.categoryId)?.name.toLowerCase() ?? '';
        final acc = store.accountById(t.accountId)?.name.toLowerCase() ?? '';
        final note = (t.note ?? '').toLowerCase();
        return cat.contains(q) || acc.contains(q) || note.contains(q);
      }).toList();
    }
    return list..sort((a, b) => b.date.compareTo(a.date));
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final txs = _filtered(store);
    final grouped = <String, List<Tx>>{};
    for (final t in txs) {
      final key = formatDate(t.date);
      grouped.putIfAbsent(key, () => []).add(t);
    }
    final totalIn = txs.where((t) => t.type == TxType.income).fold(0.0, (s, t) => s + t.amount);
    final totalOut = txs.where((t) => t.type == TxType.expense).fold(0.0, (s, t) => s + t.amount);

    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          IconButton(icon: const Icon(Icons.calendar_month), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CalendarScreen()))),
          IconButton(icon: const Icon(Icons.restore_from_trash), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RecentlyDeletedScreen()))),
          if (_selectMode)
            IconButton(icon: const Icon(Icons.close), onPressed: () => setState(() { _selectMode = false; _selected.clear(); }))
          else
            IconButton(icon: const Icon(Icons.checklist), onPressed: () => setState(() => _selectMode = true)),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search notes, category, account…'),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                _filterChip('Date range', _range != null, () async {
                  final r = await showDateRangePicker(context: context, firstDate: DateTime(2000), lastDate: DateTime(2100));
                  setState(() => _range = r);
                }),
                _filterChip('Expense', _typeFilter.contains(TxType.expense), () => setState(() {
                  _typeFilter.contains(TxType.expense) ? _typeFilter.remove(TxType.expense) : _typeFilter.add(TxType.expense);
                })),
                _filterChip('Income', _typeFilter.contains(TxType.income), () => setState(() {
                  _typeFilter.contains(TxType.income) ? _typeFilter.remove(TxType.income) : _typeFilter.add(TxType.income);
                })),
                _filterChip('Transfer', _typeFilter.contains(TxType.transfer), () => setState(() {
                  _typeFilter.contains(TxType.transfer) ? _typeFilter.remove(TxType.transfer) : _typeFilter.add(TxType.transfer);
                })),
                if (_range != null || _typeFilter.isNotEmpty || _accountFilter != null || _categoryFilter != null)
                  _filterChip('Clear', false, () => setState(() {
                    _range = null; _typeFilter.clear(); _accountFilter = null; _categoryFilter = null;
                  })),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Income: ${formatMoney(totalIn, store.data.settings.baseCurrency)}', style: const TextStyle(color: Colors.green)),
                Text('Expense: ${formatMoney(totalOut, store.data.settings.baseCurrency)}', style: const TextStyle(color: Colors.red)),
              ],
            ),
          ),
          if (_selectMode && _selected.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Text('${_selected.length} selected'),
                  const Spacer(),
                  TextButton(
                    onPressed: () async {
                      for (final id in _selected) {
                        await store.softDeleteTransaction(id);
                      }
                      setState(() { _selected.clear(); _selectMode = false; });
                    },
                    child: const Text('Delete'),
                  ),
                ],
              ),
            ),
          Expanded(
            child: txs.isEmpty
                ? const EmptyState(icon: Icons.receipt_long, message: 'No transactions match your filters')
                : ListView(
                    children: grouped.entries.map((e) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                            child: Text(e.key, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                          ),
                          ...e.value.map((t) => _txTile(context, store, t)),
                        ],
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(label: Text(label), selected: selected, onSelected: (_) => onTap()),
    );
  }

  Widget _txTile(BuildContext context, AppStore store, Tx t) {
    final cat = store.categoryById(t.categoryId);
    final acc = store.accountById(t.accountId);
    final isNeg = t.type == TxType.expense || t.type == TxType.cardPayment || t.type == TxType.loanPayment || t.type == TxType.debtPayment || t.type == TxType.installmentPayment;
    return ListTile(
      leading: _selectMode
          ? Checkbox(
              value: _selected.contains(t.id),
              onChanged: (v) => setState(() => v == true ? _selected.add(t.id) : _selected.remove(t.id)),
            )
          : IconBadge(icon: cat?.icon ?? 'other', color: cat?.color ?? '#9AA0A6'),
      title: Text(cat?.name ?? t.type.name),
      subtitle: Text(acc?.name ?? ''),
      trailing: Text(
        '${isNeg ? '-' : '+'}${formatMoney(t.amount, t.currency, showDecimals: store.data.settings.showDecimals)}',
        style: TextStyle(fontWeight: FontWeight.bold, color: isNeg ? Colors.redAccent : Colors.green),
      ),
      onTap: _selectMode
          ? () => setState(() => _selected.contains(t.id) ? _selected.remove(t.id) : _selected.add(t.id))
          : () => Navigator.push(context, MaterialPageRoute(builder: (_) => TransactionDetailScreen(tx: t))),
    );
  }
}
