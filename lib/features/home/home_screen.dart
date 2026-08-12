import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/icon_map.dart';
import '../../data/models/enums.dart';
import '../../state/app_store.dart';
import '../../widgets/glass.dart';
import '../more/more_screen.dart';
import '../reports/cashflow_forecast_screen.dart';
import '../settings/home_customize_screen.dart';
import '../transactions/transaction_detail_screen.dart';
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
      extendBodyBehindAppBar: false,
      appBar: _HomeAppBar(store: store),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
        children: [
          _netWorthCard(context, store, income, expense),
          const SizedBox(height: 16),
          TarsiInsightCard(income: income, expense: expense),
          for (final section in settings.homeSections.where((s) => s.visible))
            _buildSection(context, store, section.section, income, expense),
        ],
      ),
    );
  }

  Widget _netWorthCard(BuildContext context, AppStore store, double income, double expense) {
    final scheme = Theme.of(context).colorScheme;
    final cur = store.data.settings.baseCurrency;
    final hide = store.data.settings.balancesHidden;
    final maxVal = [income, expense, 1.0].reduce((a, b) => a > b ? a : b);
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('TOTAL NET WORTH', style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 6),
          Text(
            hide ? '••••••' : formatMoney(store.netWorth(), cur, showDecimals: store.data.settings.showDecimals),
            style: TextStyle(fontFamily: 'Lexend', fontWeight: FontWeight.w700, fontSize: 32, height: 1.1, color: scheme.onSurface),
          ),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: (income / maxVal).clamp(0, 1),
                  minHeight: 10,
                  backgroundColor: Colors.white.withValues(alpha: 0.08),
                  color: scheme.primaryContainer,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text('Income', style: TextStyle(fontFamily: 'Inter', fontSize: 11, fontWeight: FontWeight.w600, color: scheme.primary)),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: (expense / maxVal).clamp(0, 1),
                  minHeight: 10,
                  backgroundColor: Colors.white.withValues(alpha: 0.08),
                  color: scheme.errorContainer,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text('Expense', style: TextStyle(fontFamily: 'Inter', fontSize: 11, fontWeight: FontWeight.w600, color: scheme.onSurfaceVariant)),
          ]),
        ],
      ),
    );
  }

  Widget _buildSection(BuildContext context, AppStore store, HomeSection section, double income, double expense) {
    switch (section) {
      case HomeSection.summary:
        return _summaryRow(context, store, income, expense);
      case HomeSection.activityChart:
        return const SizedBox();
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

  Widget _sectionTitle(BuildContext context, String title, {Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  Widget _summaryRow(BuildContext context, AppStore store, double income, double expense) {
    final cur = store.data.settings.baseCurrency;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(context, 'This Month'),
        Row(children: [
          Expanded(child: _statMini(context, 'Income', income, cur, Theme.of(context).colorScheme.primary)),
          const SizedBox(width: 12),
          Expanded(child: _statMini(context, 'Expense', expense, cur, Theme.of(context).colorScheme.error)),
        ]),
      ],
    );
  }

  Widget _statMini(BuildContext context, String label, double value, String cur, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 4),
          Text(formatMoney(value, cur), style: TextStyle(fontFamily: 'Lexend', fontWeight: FontWeight.w700, fontSize: 18, color: color)),
        ],
      ),
    );
  }

  Widget _upcomingSection(BuildContext context, AppStore store) {
    final now = DateTime.now();
    final upcoming = store.data.plannedItems.where((p) => !p.logged && p.date.isAfter(now)).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    if (upcoming.isEmpty) return const SizedBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(context, 'Upcoming'),
        ...upcoming.take(4).map((p) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GlassCard(
                padding: const EdgeInsets.all(14),
                child: Row(children: [
                  const GlassIconBadge(icon: Icons.event_outlined, color: Colors.blueGrey),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.name, style: Theme.of(context).textTheme.titleMedium),
                        Text(formatDate(p.date), style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                  Text(formatMoney(p.amount, p.currency), style: const TextStyle(fontFamily: 'Lexend', fontWeight: FontWeight.w600)),
                ]),
              ),
            )),
      ],
    );
  }

  Widget _cardDuesSection(BuildContext context, AppStore store) {
    final cards = store.activeAccounts.where((a) => a.isCreditCard).toList();
    if (cards.isEmpty) return const SizedBox();
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(context, 'Statement Dues'),
        ...cards.map((c) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GlassCard(
                padding: const EdgeInsets.all(14),
                child: Row(children: [
                  GlassIconBadge(icon: Icons.credit_card, color: colorFromHex(c.color)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.name, style: Theme.of(context).textTheme.titleMedium),
                        Text('Due day ${c.paymentDueDay ?? '-'}', style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                  Text(formatMoney(store.usedCredit(c), c.currency), style: TextStyle(fontFamily: 'Lexend', fontWeight: FontWeight.w600, color: scheme.error)),
                ]),
              ),
            )),
      ],
    );
  }

  Widget _forecastSection(BuildContext context, AppStore store) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(
          context,
          '12-Month Forecast',
          trailing: TextButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CashflowForecastScreen())),
            child: const Text('View'),
          ),
        ),
      ],
    );
  }

  Widget _budgetsSection(BuildContext context, AppStore store) {
    final budgets = store.activeBudgets.take(3).toList();
    if (budgets.isEmpty) return const SizedBox();
    final now = DateTime.now();
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(context, 'Budget Progress'),
        GlassCard(
          child: Column(
            children: budgets.map((b) {
              final cat = store.categoryById(b.categoryId);
              final (start, end) = store.currentBudgetWindow(b, now);
              final amount = store.budgetAmountFor(b, start, end);
              final spent = store.budgetSpent(b, start, end);
              final over = amount > 0 && spent >= amount;
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text(cat?.name ?? '', style: Theme.of(context).textTheme.bodyMedium),
                      Text(
                        '${formatMoney(spent, store.data.settings.baseCurrency)} / ${formatMoney(amount, store.data.settings.baseCurrency)}',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ]),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: amount <= 0 ? 0 : (spent / amount).clamp(0, 1),
                        minHeight: 8,
                        backgroundColor: Colors.white.withValues(alpha: 0.08),
                        color: over ? scheme.error : scheme.primary,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _goalsSection(BuildContext context, AppStore store) {
    final goals = store.data.goals.where((g) => g.featuredOnHome && !g.archived).toList();
    if (goals.isEmpty) return const SizedBox();
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(context, 'Goals'),
        ...goals.map((g) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GlassCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text(g.name, style: Theme.of(context).textTheme.titleMedium),
                      Text('${(g.progress * 100).toStringAsFixed(0)}%', style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w700)),
                    ]),
                    const SizedBox(height: 8),
                    ClipRRect(borderRadius: BorderRadius.circular(999), child: LinearProgressIndicator(value: g.progress, minHeight: 8, backgroundColor: Colors.white.withValues(alpha: 0.08))),
                  ],
                ),
              ),
            )),
      ],
    );
  }

  Widget _debtsSection(BuildContext context, AppStore store) {
    final items = store.data.debts.where((d) => !d.closed).take(3).toList();
    if (items.isEmpty) return const SizedBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(context, 'Debts & Receivables'),
        ...items.map((d) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GlassCard(
                padding: const EdgeInsets.all(14),
                child: Row(children: [
                  GlassIconBadge(icon: d.direction == DebtDirection.debt ? Icons.trending_down : Icons.trending_up, color: AppTheme.debtRed),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(d.personName, style: Theme.of(context).textTheme.titleMedium),
                        Text(d.direction == DebtDirection.debt ? 'You owe' : 'Owed to you', style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                  Text(formatMoney(d.outstandingBalance, d.currency), style: const TextStyle(fontFamily: 'Lexend', fontWeight: FontWeight.w600)),
                ]),
              ),
            )),
      ],
    );
  }

  Widget _recentSection(BuildContext context, AppStore store) {
    final recent = store.liveTransactions.take(6).toList();
    if (recent.isEmpty) return const SizedBox();
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(context, 'Recent Activity'),
        ...recent.map((t) {
          final isNeg = t.type == TxType.expense || t.type == TxType.cardPayment || t.type == TxType.loanPayment || t.type == TxType.debtPayment || t.type == TxType.installmentPayment;
          final cat = store.categoryById(t.categoryId);
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GlassCard(
              padding: const EdgeInsets.all(14),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TransactionDetailScreen(tx: t))),
              child: Row(children: [
                GlassIconBadge(icon: iconFor(cat?.icon ?? 'other'), color: cat != null ? colorFromHex(cat.color) : scheme.onSurfaceVariant),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(cat?.name ?? t.type.name, style: Theme.of(context).textTheme.titleMedium),
                      Text(formatDate(t.date), style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                Text(
                  '${isNeg ? '-' : '+'}${formatMoney(t.amount, t.currency)}',
                  style: TextStyle(fontFamily: 'Lexend', fontWeight: FontWeight.w600, color: isNeg ? scheme.error : scheme.primary),
                ),
              ]),
            ),
          );
        }),
      ],
    );
  }
}

class _HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  final AppStore store;
  const _HomeAppBar({required this.store});

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppBar(
      automaticallyImplyLeading: false,
      title: Text('PeraGo!', style: TextStyle(fontFamily: 'Lexend', fontWeight: FontWeight.w700, fontSize: 24, color: scheme.primary)),
      leading: Padding(
        padding: const EdgeInsets.only(left: 20),
        child: CircleAvatar(
          radius: 16,
          backgroundColor: scheme.surfaceContainerHigh,
          child: Icon(Icons.person, size: 18, color: scheme.onSurfaceVariant),
        ),
      ),
      leadingWidth: 56,
      actions: [
        IconButton(
          icon: Icon(store.data.settings.balancesHidden ? Icons.visibility_off : Icons.visibility),
          onPressed: () => store.updateSettings((s) { s.balancesHidden = !s.balancesHidden; return s; }),
        ),
        IconButton(
          icon: const Icon(Icons.settings_outlined),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MoreScreen())),
        ),
        IconButton(
          icon: const Icon(Icons.tune),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HomeCustomizeScreen())),
        ),
        const SizedBox(width: 8),
      ],
    );
  }
}
