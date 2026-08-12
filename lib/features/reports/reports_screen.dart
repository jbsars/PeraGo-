import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/enums.dart';
import '../../state/app_store.dart';
import '../../widgets/common.dart';
import 'cashflow_forecast_screen.dart';
import 'category_drilldown_screen.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  late DateTime _start;
  late DateTime _end;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _start = DateTime(now.year, now.month, 1);
    _end = DateTime(now.year, now.month + 1, 1).subtract(const Duration(milliseconds: 1));
  }

  (DateTime, DateTime) get _prevPeriod {
    final length = _end.difference(_start);
    return (_start.subtract(length), _start.subtract(const Duration(milliseconds: 1)));
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final cur = store.data.settings.baseCurrency;
    final txs = store.transactionsInRange(_start, _end);
    final income = txs.where((t) => t.type == TxType.income).fold(0.0, (s, t) => s + t.amount);
    final expense = txs.where((t) => t.type == TxType.expense).fold(0.0, (s, t) => s + t.amount);
    final (prevStart, prevEnd) = _prevPeriod;
    final prevTxs = store.transactionsInRange(prevStart, prevEnd);
    final prevIncome = prevTxs.where((t) => t.type == TxType.income).fold(0.0, (s, t) => s + t.amount);
    final prevExpense = prevTxs.where((t) => t.type == TxType.expense).fold(0.0, (s, t) => s + t.amount);

    final expenseByCat = <String, double>{};
    for (final t in txs.where((t) => t.type == TxType.expense)) {
      if (t.isSplit) {
        for (final s in t.splits) {
          if (s.categoryId == null) continue;
          expenseByCat[s.categoryId!] = (expenseByCat[s.categoryId!] ?? 0) + s.amount;
        }
      } else if (t.categoryId != null) {
        expenseByCat[t.categoryId!] = (expenseByCat[t.categoryId!] ?? 0) + t.amount;
      }
    }
    final incomeByCat = <String, double>{};
    for (final t in txs.where((t) => t.type == TxType.income)) {
      if (t.categoryId != null) incomeByCat[t.categoryId!] = (incomeByCat[t.categoryId!] ?? 0) + t.amount;
    }

    final topCats = expenseByCat.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports & Statistics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.date_range),
            onPressed: () async {
              final r = await showDateRangePicker(context: context, firstDate: DateTime(2000), lastDate: DateTime(2100), initialDateRange: DateTimeRange(start: _start, end: _end));
              if (r != null) setState(() { _start = r.start; _end = r.end; });
            },
          ),
          IconButton(icon: const Icon(Icons.trending_up), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CashflowForecastScreen()))),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('${formatDate(_start)} - ${formatDate(_end)}', style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _statTile('Income', income, prevIncome, cur, Colors.green)),
            const SizedBox(width: 8),
            Expanded(child: _statTile('Expense', expense, prevExpense, cur, Colors.redAccent)),
          ]),
          const SizedBox(height: 8),
          _statTile('Net Flow', income - expense, (prevIncome - prevExpense), cur, null),
          const SizedBox(height: 8),
          Text('${txs.length} transactions', style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 24),
          if (expenseByCat.isNotEmpty) ...[
            const Text('Expense Distribution', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            SizedBox(height: 180, child: _pieChart(store, expenseByCat)),
          ],
          const SizedBox(height: 16),
          if (topCats.isNotEmpty) ...[
            const Text('Top Spending Categories', style: TextStyle(fontWeight: FontWeight.bold)),
            ...topCats.take(6).map((e) {
              final cat = store.categoryById(e.key);
              return ListTile(
                leading: IconBadge(icon: cat?.icon ?? 'other', color: cat?.color ?? '#9AA0A6'),
                title: Text(cat?.name ?? 'Uncategorized'),
                trailing: Text(formatMoney(e.value, cur)),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CategoryDrilldownScreen(categoryId: e.key, start: _start, end: _end))),
              );
            }),
          ],
          const SizedBox(height: 16),
          const Text('6-Month Trend', style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(height: 160, child: _trendChart(store)),
        ],
      ),
    );
  }

  Widget _statTile(String label, double value, double prev, String cur, Color? color) {
    final pct = prev == 0 ? 0.0 : ((value - prev) / prev.abs()) * 100;
    return CardBox(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(formatMoney(value, cur), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: color)),
          if (prev != 0)
            Text('${pct >= 0 ? '+' : ''}${pct.toStringAsFixed(0)}% vs prior period', style: TextStyle(fontSize: 12, color: pct >= 0 ? Colors.green : Colors.redAccent)),
        ],
      ),
    );
  }

  Widget _pieChart(AppStore store, Map<String, double> data) {
    final entries = data.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final total = entries.fold(0.0, (s, e) => s + e.value);
    return Row(
      children: [
        Expanded(
          child: PieChart(PieChartData(
            sections: entries.map((e) {
              final cat = store.categoryById(e.key);
              return PieChartSectionData(
                value: e.value,
                title: '${(e.value / total * 100).toStringAsFixed(0)}%',
                color: cat != null ? colorFromHex(cat.color) : Colors.grey,
                radius: 60,
                titleStyle: const TextStyle(fontSize: 10, color: Colors.white),
              );
            }).toList(),
            sectionsSpace: 2,
            centerSpaceRadius: 30,
          )),
        ),
        Expanded(
          child: ListView(
            children: entries.take(5).map((e) {
              final cat = store.categoryById(e.key);
              return Row(children: [
                Container(width: 10, height: 10, color: cat != null ? colorFromHex(cat.color) : Colors.grey),
                const SizedBox(width: 6),
                Expanded(child: Text(cat?.name ?? '', style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis)),
              ]);
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _trendChart(AppStore store) {
    final now = DateTime.now();
    final months = List.generate(6, (i) => DateTime(now.year, now.month - 5 + i, 1));
    final incomeVals = <double>[];
    final expenseVals = <double>[];
    for (final m in months) {
      final end = DateTime(m.year, m.month + 1, 1).subtract(const Duration(milliseconds: 1));
      final t = store.transactionsInRange(m, end);
      incomeVals.add(t.where((x) => x.type == TxType.income).fold(0.0, (s, x) => s + x.amount));
      expenseVals.add(t.where((x) => x.type == TxType.expense).fold(0.0, (s, x) => s + x.amount));
    }
    final maxY = [...incomeVals, ...expenseVals, 1.0].reduce((a, b) => a > b ? a : b);
    return BarChart(BarChartData(
      maxY: maxY * 1.2,
      titlesData: FlTitlesData(
        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (v, m) {
          final i = v.toInt();
          if (i < 0 || i >= months.length) return const SizedBox();
          return Text(formatMonthYear(months[i]).split(' ')[0], style: const TextStyle(fontSize: 9));
        })),
      ),
      borderData: FlBorderData(show: false),
      barGroups: List.generate(months.length, (i) => BarChartGroupData(x: i, barRods: [
        BarChartRodData(toY: incomeVals[i], color: Colors.green, width: 6),
        BarChartRodData(toY: expenseVals[i], color: Colors.redAccent, width: 6),
      ])),
    ));
  }
}
