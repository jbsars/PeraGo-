import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/enums.dart';
import '../../state/app_store.dart';
import '../../widgets/common.dart';

class MonthForecast {
  final DateTime month;
  double income = 0;
  double expense = 0;
  double get net => income - expense;
  MonthForecast(this.month);
}

class CashflowForecastScreen extends StatelessWidget {
  final String? accountId;
  const CashflowForecastScreen({super.key, this.accountId});

  List<MonthForecast> _compute(AppStore store) {
    final base = store.data.settings.baseCurrency;
    final now = DateTime.now();
    final months = List.generate(12, (i) => DateTime(now.year, now.month + i, 1));
    final forecasts = months.map((m) => MonthForecast(m)).toList();

    MonthForecast? forMonth(DateTime d) {
      for (final f in forecasts) {
        if (f.month.year == d.year && f.month.month == d.month) return f;
      }
      return null;
    }

    for (final t in store.liveTransactions) {
      if (accountId != null && t.accountId != accountId && t.toAccountId != accountId) continue;
      final f = forMonth(t.date);
      if (f == null) continue;
      final amt = convertCurrency(t.amount, t.currency, base);
      if (t.type == TxType.income || t.type == TxType.receivableCollection) f.income += amt;
      if (t.type == TxType.expense || t.type == TxType.cardPayment || t.type == TxType.loanPayment || t.type == TxType.installmentPayment || t.type == TxType.debtPayment) {
        f.expense += amt;
      }
    }

    for (final p in store.data.plannedItems.where((p) => !p.logged)) {
      final f = forMonth(p.date);
      if (f == null) continue;
      final amt = convertCurrency(p.amount, p.currency, base);
      if (p.kind == RecurrenceKind.income) f.income += amt; else f.expense += amt;
    }

    for (final s in store.data.recurringSchedules.where((s) => s.active)) {
      var due = s.nextDueDate ?? s.startDate;
      var guard = 0;
      while (due.isBefore(months.last.add(const Duration(days: 31))) && guard < 60) {
        guard++;
        if (s.stopDate != null && due.isAfter(s.stopDate!)) break;
        final f = forMonth(due);
        if (f != null) {
          final amt = convertCurrency(s.amount, s.currency, base);
          if (s.kind == RecurrenceKind.income) f.income += amt; else f.expense += amt;
        }
        switch (s.frequency) {
          case RecurrenceFrequency.daily:
            due = due.add(const Duration(days: 1));
            break;
          case RecurrenceFrequency.weekly:
            due = due.add(const Duration(days: 7));
            break;
          case RecurrenceFrequency.biweekly:
            due = due.add(const Duration(days: 14));
            break;
          case RecurrenceFrequency.twiceMonthly:
          case RecurrenceFrequency.monthly:
            due = DateTime(due.year, due.month + 1, due.day);
            break;
          case RecurrenceFrequency.quarterly:
            due = DateTime(due.year, due.month + 3, due.day);
            break;
          case RecurrenceFrequency.yearly:
            due = DateTime(due.year + 1, due.month, due.day);
            break;
        }
      }
    }

    for (final plan in store.data.installmentPlans.where((p) => !p.archived)) {
      if (accountId != null && plan.cardAccountId != accountId) continue;
      for (final pay in plan.payments.where((p) => !p.paid)) {
        final f = forMonth(pay.dueDate);
        if (f != null) f.expense += pay.amount;
      }
    }

    for (final d in store.data.debts.where((d) => !d.closed && d.dueDate != null)) {
      final f = forMonth(d.dueDate!);
      if (f == null) continue;
      final amt = convertCurrency(d.outstandingBalance, d.currency, base);
      if (d.direction == DebtDirection.debt) f.expense += amt; else f.income += amt;
    }

    return forecasts;
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final forecasts = _compute(store);
    final maxVal = forecasts.fold(0.0, (m, f) => [m, f.income, f.expense].reduce((a, b) => a > b ? a : b));

    return Scaffold(
      appBar: AppBar(title: const Text('Cashflow Forecast')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SizedBox(
            height: 220,
            child: BarChart(BarChartData(
              maxY: maxVal * 1.2 + 1,
              titlesData: FlTitlesData(
                leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (v, m) {
                  final i = v.toInt();
                  if (i < 0 || i >= forecasts.length) return const SizedBox();
                  return Text(formatMonthYear(forecasts[i].month).split(' ')[0], style: const TextStyle(fontSize: 9));
                })),
              ),
              borderData: FlBorderData(show: false),
              barGroups: List.generate(forecasts.length, (i) => BarChartGroupData(x: i, barRods: [
                BarChartRodData(toY: forecasts[i].income, color: Colors.green, width: 6),
                BarChartRodData(toY: forecasts[i].expense, color: Colors.redAccent, width: 6),
              ])),
            )),
          ),
          const SizedBox(height: 16),
          ...forecasts.map((f) => CardBox(
                padding: const EdgeInsets.all(12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(formatMonthYear(f.month)),
                    Row(children: [
                      Text(formatMoney(f.net, store.data.settings.baseCurrency),
                          style: TextStyle(fontWeight: FontWeight.bold, color: f.net < 0 ? Colors.redAccent : Colors.green)),
                      if (f.net < 0) const Padding(padding: EdgeInsets.only(left: 6), child: Icon(Icons.warning_amber, color: Colors.orange, size: 18)),
                    ]),
                  ],
                ),
              ))
              .toList()
              .expand((w) => [w, const SizedBox(height: 8)]),
        ],
      ),
    );
  }
}
