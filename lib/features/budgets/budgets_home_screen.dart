import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../state/app_store.dart';
import '../../widgets/common.dart';
import 'budget_form_screen.dart';
import 'upcoming_screen.dart';

class BudgetsHomeScreen extends StatelessWidget {
  const BudgetsHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Budgets'),
          bottom: const TabBar(tabs: [Tab(text: 'Budgets'), Tab(text: 'Upcoming')]),
        ),
        body: const TabBarView(children: [_BudgetsList(), UpcomingScreen()]),
        floatingActionButton: Builder(builder: (context) {
          final tabIndex = DefaultTabController.of(context).index;
          return tabIndex == 0
              ? FloatingActionButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BudgetFormScreen())),
                  child: const Icon(Icons.add),
                )
              : const SizedBox.shrink();
        }),
      ),
    );
  }
}

class _BudgetsList extends StatelessWidget {
  const _BudgetsList();

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final budgets = store.activeBudgets;
    if (budgets.isEmpty) {
      return const EmptyState(icon: Icons.pie_chart_outline, message: 'No budgets yet. Create one to start tracking category spending.');
    }
    final now = DateTime.now();
    return ListView(
      padding: const EdgeInsets.only(bottom: 96),
      children: budgets.map((b) {
        final cat = store.categoryById(b.categoryId);
        final (start, end) = store.currentBudgetWindow(b, now);
        final amount = store.budgetAmountFor(b, start, end);
        final spent = store.budgetSpent(b, start, end);
        final remaining = amount - spent;
        final progress = amount <= 0 ? 0.0 : (spent / amount).clamp(0, 1.5).toDouble();
        final over = spent > amount;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: CardBox(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BudgetFormScreen(existing: b))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconBadge(icon: cat?.icon ?? 'category', color: cat?.color ?? '#4F8EF7', size: 32),
                    const SizedBox(width: 8),
                    Expanded(child: Text(cat?.name ?? 'Category', style: const TextStyle(fontWeight: FontWeight.bold))),
                    Text(b.period.name),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress.clamp(0, 1),
                    minHeight: 8,
                    color: over ? Colors.redAccent : (progress > 0.85 ? Colors.orange : Theme.of(context).colorScheme.primary),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Spent ${formatMoney(spent, store.data.settings.baseCurrency)}'),
                    Text(
                      over ? 'Over by ${formatMoney(-remaining, store.data.settings.baseCurrency)}' : 'Left ${formatMoney(remaining, store.data.settings.baseCurrency)}',
                      style: TextStyle(color: over ? Colors.redAccent : Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
