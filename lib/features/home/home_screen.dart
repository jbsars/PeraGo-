import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/enums.dart';
import '../../state/app_store.dart';
import '../../widgets/common.dart';
import '../reports/cashflow_forecast_screen.dart';
import '../settings/home_customize_screen.dart';
import 'tarsi_insight.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final settings = store.data.settings;
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);
    final monthEnd = DateTime(now.year, now.month + 1, 1).subtract(const Duration(milliseconds: 1));
    final txs = store.transactionsInRange(monthStart, monthEnd);
    final income = txs.where((t) => t.type == TxType.income).fold(0.0, (s, t) => s + t.amount);
    final expense = txs.where((t) => t.type == TxType.expense).fold(0.0, (s, t) => s + t.amount);

    return Scaffold(
      appBar: AppBar(
        title: const Text('PeraGo'),
        actions: [
          IconButton(icon: const Icon(Icons.tune), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HomeCustomizeScreen()))),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {},
        child: ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TarsiInsightCard(income: income, expense: expense),
            ),
            for (final section in settings.homeSections.where((s) => s.visible))
              _buildSection(context, store, section.section, income, expense),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, AppStore store, HomeSection section, double income, double expense) {
    switch (section) {
      case HomeSection.summary:
        return _summaryCard(context, store, income, expense);
      case HomeSection.activityChart:
        return _activityChart(context, store);
      case HomeSection.upcoming:
        return _upcomingSection(context, store);
      case HomeSection.cardDues:
        return _cardDuesSection(context, store);
      case HomeSection.forecast:
        return _forecastSection(context, store);
      case HomeSection.budgets:
        return _budgetsSection(context, store);
      case HomeSection.goals:
        return _goalsSection(context, store);
      case HomeSection.debts:
        return _debtsSection(context, store);
      case HomeSection.recent:
        return _recentSection(context, store);
    }
  }

  Widget _summaryCard(BuildContext context, AppStore store, double income, double expense) {
    final cur = store.data.settings.baseCurrency;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: CardBox(
        child: Row(
          children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Income', style: TextStyle(color: Colors.grey)),
                Text(formatMoney(income, cur), style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 18)),
              ]),
            ),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Expense', style: TextStyle(color: Colors.grey)),
                Text(formatMoney(expense, cur), style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 18)),
              ]),
            ),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Net', style: TextStyle(color: Colors.grey)),
                Text(formatMoney(income - expense, cur), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _activityChart(BuildContext context, AppStore store) {
    final now = DateTime.now();
    final days = List.generate(7, (i) => now.subtract(Duration(days: 6 - i)));
    final totals = days.map((d) {
      return store.liveTransactions
          .where((t) => t.type == TxType.expense && t.date.year == d.year && t.date.month == d.month && t.date.day == d.day)
          .fold(0.0, (s, t) => s + t.amount);
    }).toList();
    final maxY = (totals.isEmpty ? 1.0 : totals.reduce((a, b) => a > b ? a : b)).clamp(1, double.infinity);
    return Column(
      children: [
        const SectionHeader(title: 'Last 7 days'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SizedBox(
            height: 140,
            child: BarChart(BarChartData(
              maxY: maxY.toDouble() * 1.2,
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (v, meta) {
                      final i = v.toInt();
                      if (i < 0 || i >= days.length) return const SizedBox();
                      return Text(formatWeekday(days[i]), style: const TextStyle(fontSize: 10));
                    },
                  ),
                ),
              ),
              barGroups: List.generate(days.length, (i) => BarChartGroupData(x: i, barRods: [
                BarChartRodData(toY: totals[i], color: Theme.of(context).colorScheme.primary, width: 16, borderRadius: BorderRadius.circular(4)),
              ])),
            )),
          ),
        ),
      ],
    );
  }

  Widget _upcomingSection(BuildContext context, AppStore store) {
    final now = DateTime.now();
    final upcoming = store.data.plannedItems.where((p) => !p.logged && p.date.isAfter(now)).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    if (upcoming.isEmpty) return const SizedBox();
    return Column(children: [
      const SectionHeader(title: 'Upcoming'),
      ...upcoming.take(5).map((p) => ListTile(
            title: Text(p.name),
            subtitle: Text(formatDate(p.date)),
            trailing: Text(formatMoney(p.amount, p.currency)),
          )),
    ]);
  }

  Widget _cardDuesSection(BuildContext context, AppStore store) {
    final cards = store.activeAccounts.where((a) => a.isCreditCard).toList();
    if (cards.isEmpty) return const SizedBox();
    return Column(children: [
      const SectionHeader(title: 'Statement dues'),
      ...cards.map((c) => ListTile(
            leading: IconBadge(icon: c.icon, color: c.color),
            title: Text(c.name),
            subtitle: Text('Due day ${c.paymentDueDay ?? '-'}'),
            trailing: Text(formatMoney(store.usedCredit(c), c.currency)),
          )),
    ]);
  }

  Widget _forecastSection(BuildContext context, AppStore store) {
    return Column(children: [
      SectionHeader(
        title: '12-month forecast',
        trailing: TextButton(
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CashflowForecastScreen())),
          child: const Text('View'),
        ),
      ),
    ]);
  }

  Widget _budgetsSection(BuildContext context, AppStore store) {
    final budgets = store.activeBudgets.take(3).toList();
    if (budgets.isEmpty) return const SizedBox();
    final now = DateTime.now();
    return Column(children: [
      const SectionHeader(title: 'Budgets'),
      ...budgets.map((b) {
        final cat = store.categoryById(b.categoryId);
        final (start, end) = store.currentBudgetWindow(b, now);
        final amount = store.budgetAmountFor(b, start, end);
        final spent = store.budgetSpent(b, start, end);
        return ListTile(
          leading: IconBadge(icon: cat?.icon ?? 'category', color: cat?.color ?? '#4F8EF7'),
          title: Text(cat?.name ?? ''),
          subtitle: LinearProgressIndicator(value: amount <= 0 ? 0 : (spent / amount).clamp(0, 1)),
          trailing: Text('${formatMoney(spent, store.data.settings.baseCurrency)} / ${formatMoney(amount, store.data.settings.baseCurrency)}'),
        );
      }),
    ]);
  }

  Widget _goalsSection(BuildContext context, AppStore store) {
    final goals = store.data.goals.where((g) => g.featuredOnHome && !g.archived).toList();
    if (goals.isEmpty) return const SizedBox();
    return Column(children: [
      const SectionHeader(title: 'Goals'),
      ...goals.map((g) => ListTile(
            title: Text(g.name),
            subtitle: LinearProgressIndicator(value: g.progress),
            trailing: Text('${(g.progress * 100).toStringAsFixed(0)}%'),
          )),
    ]);
  }

  Widget _debtsSection(BuildContext context, AppStore store) {
    final items = store.data.debts.where((d) => !d.closed).take(3).toList();
    if (items.isEmpty) return const SizedBox();
    return Column(children: [
      const SectionHeader(title: 'Debts & Receivables'),
      ...items.map((d) => ListTile(
            title: Text(d.personName),
            subtitle: Text(d.direction.name),
            trailing: Text(formatMoney(d.outstandingBalance, d.currency)),
          )),
    ]);
  }

  Widget _recentSection(BuildContext context, AppStore store) {
    final recent = store.liveTransactions.take(6).toList();
    if (recent.isEmpty) return const SizedBox();
    return Column(children: [
      const SectionHeader(title: 'Recent activity'),
      ...recent.map((t) => ListTile(
            title: Text(store.categoryById(t.categoryId)?.name ?? t.type.name),
            subtitle: Text(formatDate(t.date)),
            trailing: Text(formatMoney(t.amount, t.currency)),
          )),
    ]);
  }
}
