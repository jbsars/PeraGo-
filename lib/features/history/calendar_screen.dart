import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/enums.dart';
import '../../state/app_store.dart';
import '../transactions/add_transaction_screen.dart';
import '../transactions/transaction_detail_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime? _selectedDay;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final firstWeekday = DateTime(_month.year, _month.month, 1).weekday % 7;
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final dayTotals = <int, double>{};
    for (final t in store.liveTransactions) {
      if (t.date.year == _month.year && t.date.month == _month.month) {
        if (t.type == TxType.expense) {
          dayTotals[t.date.day] = (dayTotals[t.date.day] ?? 0) + t.amount;
        }
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(formatMonthYear(_month)),
        actions: [
          IconButton(icon: const Icon(Icons.chevron_left), onPressed: () => setState(() => _month = DateTime(_month.year, _month.month - 1))),
          IconButton(icon: const Icon(Icons.chevron_right), onPressed: () => setState(() => _month = DateTime(_month.year, _month.month + 1))),
        ],
      ),
      body: Column(
        children: [
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7),
            itemCount: firstWeekday + daysInMonth,
            itemBuilder: (_, i) {
              if (i < firstWeekday) return const SizedBox();
              final day = i - firstWeekday + 1;
              final total = dayTotals[day];
              final isSelected = _selectedDay?.day == day && _selectedDay?.month == _month.month;
              return GestureDetector(
                onTap: () => setState(() => _selectedDay = DateTime(_month.year, _month.month, day)),
                child: Container(
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: isSelected ? Theme.of(context).colorScheme.primaryContainer : null,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('$day'),
                      if (total != null) Container(width: 5, height: 5, decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle)),
                    ],
                  ),
                ),
              );
            },
          ),
          const Divider(),
          if (_selectedDay != null) Expanded(child: _dayDetail(context, store)),
        ],
      ),
      floatingActionButton: _selectedDay == null
          ? null
          : FloatingActionButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddTransactionScreen(type: TxType.expense))),
              child: const Icon(Icons.add),
            ),
    );
  }

  Widget _dayDetail(BuildContext context, AppStore store) {
    final txs = store.liveTransactions.where((t) =>
        t.date.year == _selectedDay!.year && t.date.month == _selectedDay!.month && t.date.day == _selectedDay!.day).toList();
    if (txs.isEmpty) {
      return Center(child: Text('No activity on ${formatDate(_selectedDay!)}'));
    }
    return ListView(
      children: txs.map((t) => ListTile(
            title: Text(store.categoryById(t.categoryId)?.name ?? t.type.name),
            trailing: Text(formatMoney(t.amount, t.currency)),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TransactionDetailScreen(tx: t))),
          )).toList(),
    );
  }
}
