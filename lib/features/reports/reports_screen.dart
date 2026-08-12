import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/icon_map.dart';
import '../../data/models/enums.dart';
import '../../state/app_store.dart';
import '../../widgets/glass.dart';
import '../home/tarsi_insight.dart';
import '../more/more_screen.dart';
import 'cashflow_forecast_screen.dart';
import 'category_drilldown_screen.dart';

enum _Period { month, quarter, year, custom }

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  _Period _period = _Period.month;
  DateTimeRange? _customRange;

  (DateTime, DateTime) get _range {
    final now = DateTime.now();
    switch (_period) {
      case _Period.month:
        return (DateTime(now.year, now.month, 1), DateTime(now.year, now.month + 1, 1).subtract(const Duration(milliseconds: 1)));
      case _Period.quarter:
        final qStartMonth = ((now.month - 1) ~/ 3) * 3 + 1;
        return (DateTime(now.year, qStartMonth, 1), DateTime(now.year, qStartMonth + 3, 1).subtract(const Duration(milliseconds: 1)));
      case _Period.year:
        return (DateTime(now.year, 1, 1), DateTime(now.year, 12, 31, 23, 59, 59));
      case _Period.custom:
        final r = _customRange ?? DateTimeRange(start: DateTime(now.year, now.month, 1), end: now);
        return (r.start, r.end);
    }
  }

  (DateTime, DateTime) get _prevRange {
    final (start, end) = _range;
    final length = end.difference(start);
    return (start.subtract(length), start.subtract(const Duration(milliseconds: 1)));
  }

  Future<void> _pickCustom() async {
    final r = await showDateRangePicker(context: context, firstDate: DateTime(2000), lastDate: DateTime(2100));
    if (r != null) setState(() { _customRange = r; _period = _Period.custom; });
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final scheme = Theme.of(context).colorScheme;
    final cur = store.data.settings.baseCurrency;
    final (start, end) = _range;
    final txs = store.transactionsInRange(start, end);
    final income = txs.where((t) => t.type == TxType.income).fold(0.0, (s, t) => s + t.amount);
    final expense = txs.where((t) => t.type == TxType.expense).fold(0.0, (s, t) => s + t.amount);
    final (prevStart, prevEnd) = _prevRange;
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
    final topCats = expenseByCat.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Stats'),
        leading: Padding(
          padding: const EdgeInsets.only(left: 20),
          child: CircleAvatar(radius: 16, backgroundColor: scheme.surfaceContainerHigh, child: Icon(Icons.person, size: 18, color: scheme.onSurfaceVariant)),
        ),
        leadingWidth: 56,
        actions: [
          IconButton(icon: const Icon(Icons.date_range), onPressed: _pickCustom),
          IconButton(icon: const Icon(Icons.settings_outlined), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MoreScreen()))),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
        children: [
          GlassSegmented<_Period>(
            values: const [_Period.month, _Period.quarter, _Period.year, _Period.custom],
            labels: const ['Month', 'Quarter', 'Year', 'Custom'],
            selected: _period,
            onChanged: (p) {
              if (p == _Period.custom) {
                _pickCustom();
              } else {
                setState(() => _period = p);
              }
            },
          ),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(child: _statCard(context, 'Income', income, prevIncome, cur, scheme.primary, Icons.arrow_downward)),
            const SizedBox(width: 12),
            Expanded(child: _statCard(context, 'Expense', expense, prevExpense, cur, scheme.error, Icons.arrow_upward)),
          ]),
          const SizedBox(height: 12),
          _netFlowCard(context, income, expense, prevIncome - prevExpense, cur),
          const SizedBox(height: 12),
          Text('${txs.length} transactions', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 24),
          if (expenseByCat.isNotEmpty) ...[
            Text('Spending Distribution', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            GlassCard(child: SizedBox(height: 220, child: _donut(context, store, expenseByCat, cur))),
            const SizedBox(height: 24),
          ],
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('6-Month Trend', style: Theme.of(context).textTheme.headlineSmall),
            TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CashflowForecastScreen())), child: const Text('Forecast')),
          ]),
          const SizedBox(height: 12),
          GlassCard(child: SizedBox(height: 180, child: _trendChart(context, store))),
          const SizedBox(height: 20),
          TarsiInsightCard(income: income, expense: expense),
          if (topCats.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text('Top Categories', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                children: topCats.take(6).map((e) {
                  final cat = store.categoryById(e.key);
                  final pct = expenseByCat.values.fold(0.0, (s, v) => s + v) == 0 ? 0.0 : e.value / expenseByCat.values.fold(0.0, (s, v) => s + v);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: InkWell(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CategoryDrilldownScreen(categoryId: e.key, start: start, end: end))),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                            Row(children: [
                              GlassIconBadge(icon: iconFor(cat?.icon ?? 'other'), color: cat != null ? colorFromHex(cat.color) : scheme.onSurfaceVariant, size: 36),
                              const SizedBox(width: 10),
                              Text(cat?.name ?? 'Uncategorized', style: Theme.of(context).textTheme.titleMedium),
                            ]),
                            Text(formatMoney(e.value, cur), style: const TextStyle(fontFamily: 'Lexend', fontWeight: FontWeight.w700)),
                          ]),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(value: pct, minHeight: 10, backgroundColor: Colors.white.withValues(alpha: 0.08), color: cat != null ? colorFromHex(cat.color) : scheme.primary),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _statCard(BuildContext context, String label, double value, double prev, String cur, Color color, IconData icon) {
    final pct = prev == 0 ? null : ((value - prev) / prev.abs()) * 100;
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [Icon(icon, size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant), const SizedBox(width: 6), Text(label.toUpperCase(), style: Theme.of(context).textTheme.labelMedium)]),
          const SizedBox(height: 8),
          Text(formatMoney(value, cur), style: const TextStyle(fontFamily: 'Lexend', fontWeight: FontWeight.w700, fontSize: 20)),
          if (pct != null) ...[
            const SizedBox(height: 4),
            Text('${pct >= 0 ? '+' : ''}${pct.toStringAsFixed(1)}% vs prior', style: TextStyle(fontSize: 11, color: color)),
          ],
        ],
      ),
    );
  }

  Widget _netFlowCard(BuildContext context, double income, double expense, double prevNet, String cur) {
    final scheme = Theme.of(context).colorScheme;
    final net = income - expense;
    return GlassCard(
      child: Row(children: [
        Icon(Icons.account_balance_outlined, color: scheme.secondary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('NET FLOW', style: Theme.of(context).textTheme.labelMedium),
              Text(formatMoney(net, cur), style: TextStyle(fontFamily: 'Lexend', fontWeight: FontWeight.w700, fontSize: 22, color: scheme.secondary)),
            ],
          ),
        ),
        Icon(net >= 0 ? Icons.check_circle : Icons.warning_amber, color: net >= 0 ? scheme.primary : scheme.error),
      ]),
    );
  }

  Widget _donut(BuildContext context, AppStore store, Map<String, double> data, String cur) {
    final entries = data.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final total = entries.fold(0.0, (s, e) => s + e.value);
    return Row(
      children: [
        Expanded(
          flex: 5,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(PieChartData(
                sections: entries.map((e) {
                  final cat = store.categoryById(e.key);
                  return PieChartSectionData(
                    value: e.value,
                    title: '',
                    color: cat != null ? colorFromHex(cat.color) : Colors.grey,
                    radius: 34,
                  );
                }).toList(),
                sectionsSpace: 2,
                centerSpaceRadius: 55,
              )),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Total', style: Theme.of(context).textTheme.labelMedium),
                  Text(formatMoney(total, cur, showDecimals: false), style: Theme.of(context).textTheme.headlineSmall),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          flex: 4,
          child: ListView(
            children: entries.take(5).map((e) {
              final cat = store.categoryById(e.key);
              final pct = total == 0 ? 0 : (e.value / total * 100);
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(children: [
                  Container(width: 10, height: 10, decoration: BoxDecoration(color: cat != null ? colorFromHex(cat.color) : Colors.grey, shape: BoxShape.circle)),
                  const SizedBox(width: 6),
                  Expanded(child: Text('${cat?.name ?? ''} (${pct.toStringAsFixed(0)}%)', style: Theme.of(context).textTheme.bodySmall, overflow: TextOverflow.ellipsis)),
                ]),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _trendChart(BuildContext context, AppStore store) {
    final scheme = Theme.of(context).colorScheme;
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
      gridData: const FlGridData(show: false),
      titlesData: FlTitlesData(
        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (v, m) {
          final i = v.toInt();
          if (i < 0 || i >= months.length) return const SizedBox();
          return Padding(padding: const EdgeInsets.only(top: 6), child: Text(formatMonthYear(months[i]).split(' ')[0], style: Theme.of(context).textTheme.labelSmall));
        })),
      ),
      borderData: FlBorderData(show: false),
      barGroups: List.generate(months.length, (i) => BarChartGroupData(x: i, barRods: [
        BarChartRodData(toY: incomeVals[i], color: scheme.primaryContainer, width: 6, borderRadius: BorderRadius.circular(3)),
        BarChartRodData(toY: expenseVals[i], color: scheme.error.withValues(alpha: 0.8), width: 6, borderRadius: BorderRadius.circular(3)),
      ])),
    ));
  }
}
