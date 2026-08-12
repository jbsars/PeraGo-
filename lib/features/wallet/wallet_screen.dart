import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/icon_map.dart';
import '../../data/models/account.dart';
import '../../data/models/enums.dart';
import '../../state/app_store.dart';
import '../../widgets/glass.dart';
import '../home/tarsi_insight.dart';
import '../more/more_screen.dart';
import 'account_detail_screen.dart';
import 'account_form_screen.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final scheme = Theme.of(context).colorScheme;
    final accounts = store.activeAccounts;
    final cash = accounts.where((a) => [AccountKind.cash, AccountKind.debit, AccountKind.bank, AccountKind.ewallet].contains(a.kind)).toList();
    final cards = accounts.where((a) => a.isCreditCard).toList();
    final loans = accounts.where((a) => a.isLoan).toList();
    final assets = accounts.where((a) => a.isAsset).toList();
    final investments = accounts.where((a) => a.isInvestment).toList();
    final hide = store.data.settings.balancesHidden;
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);
    final monthTxs = store.transactionsInRange(monthStart, now);
    final monthIncome = monthTxs.where((t) => t.type == TxType.income).fold(0.0, (s, t) => s + t.amount);
    final monthExpense = monthTxs.where((t) => t.type == TxType.expense).fold(0.0, (s, t) => s + t.amount);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text('PeraGo!', style: TextStyle(fontFamily: 'Lexend', fontWeight: FontWeight.w700, fontSize: 24, color: scheme.primary)),
        leading: Padding(
          padding: const EdgeInsets.only(left: 20),
          child: CircleAvatar(radius: 16, backgroundColor: scheme.surfaceContainerHigh, child: Icon(Icons.person, size: 18, color: scheme.onSurfaceVariant)),
        ),
        leadingWidth: 56,
        actions: [
          IconButton(
            icon: Icon(hide ? Icons.visibility_off : Icons.visibility),
            onPressed: () => store.updateSettings((s) { s.balancesHidden = !s.balancesHidden; return s; }),
          ),
          IconButton(icon: const Icon(Icons.settings_outlined), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MoreScreen()))),
          const SizedBox(width: 8),
        ],
      ),
      body: accounts.isEmpty
          ? _emptyState(context)
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Wallet', style: Theme.of(context).textTheme.headlineLarge),
                          const SizedBox(height: 4),
                          Text(
                            hide ? '••••••' : formatMoney(store.netWorth(), store.data.settings.baseCurrency),
                            style: TextStyle(fontFamily: 'Lexend', fontWeight: FontWeight.w600, fontSize: 16, color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    GradientButton(
                      label: 'Add Account',
                      icon: Icons.add,
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AccountFormScreen())),
                    ),
                  ],
                ),
                if (cash.isNotEmpty) ..._sectionCashBanking(context, store, cash, hide),
                if (cards.isNotEmpty) ..._sectionCreditCards(context, store, cards),
                if (investments.isNotEmpty) ..._sectionInvestments(context, store, investments, hide),
                if (loans.isNotEmpty) ..._sectionSimpleGrid(context, store, 'Loans', loans, hide, Icons.handshake_outlined),
                if (assets.isNotEmpty) ..._sectionSimpleGrid(context, store, 'Assets', assets, hide, Icons.home_work_outlined),
                const SizedBox(height: 24),
                TarsiInsightCard(income: monthIncome, expense: monthExpense),
              ],
            ),
    );
  }

  Widget _emptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.account_balance_wallet_outlined, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            const Text('No accounts yet. Add your first account to start tracking your money.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            GradientButton(label: 'Add Account', icon: Icons.add, onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AccountFormScreen()))),
          ],
        ),
      ),
    );
  }

  List<Widget> _sectionCashBanking(BuildContext context, AppStore store, List<Account> accts, bool hide) {
    return [
      _sectionHeader(context, 'Cash & Banking', Icons.account_balance_outlined),
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.5,
        children: accts.map((a) {
          final bal = store.accountBalance(a.id);
          return GlassCard(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AccountDetailScreen(accountId: a.id))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  GlassIconBadge(icon: iconFor(a.icon), color: colorFromHex(a.color), size: 36),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(a.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleMedium),
                  ),
                ]),
                const Spacer(),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    hide ? '••••' : formatMoney(bal, a.currency),
                    style: TextStyle(fontFamily: 'Lexend', fontWeight: FontWeight.w700, fontSize: 18, color: Theme.of(context).colorScheme.primary),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    ];
  }

  List<Widget> _sectionCreditCards(BuildContext context, AppStore store, List<Account> cards) {
    final scheme = Theme.of(context).colorScheme;
    return [
      _sectionHeader(context, 'Credit Cards', Icons.credit_card),
      GlassCard(
        child: Column(
          children: List.generate(cards.length, (i) {
            final c = cards[i];
            final util = store.creditUtilization(c);
            return Column(
              children: [
                if (i > 0) Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Divider(color: Colors.white.withValues(alpha: 0.08), height: 1)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(children: [
                      GlassIconBadge(icon: Icons.credit_card, color: colorFromHex(c.color), size: 32),
                      const SizedBox(width: 8),
                      Text(c.name, style: Theme.of(context).textTheme.titleMedium),
                    ]),
                    Text('Limit: ${formatMoney(c.creditLimit ?? 0, c.currency, showDecimals: false)}', style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(value: util, minHeight: 8, backgroundColor: Colors.white.withValues(alpha: 0.08), color: scheme.error),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${formatMoney(store.usedCredit(c), c.currency, showDecimals: false)} used', style: TextStyle(color: scheme.error, fontSize: 12)),
                    Text('${formatMoney(store.availableCredit(c), c.currency, showDecimals: false)} avail', style: TextStyle(color: scheme.primary, fontSize: 12)),
                  ],
                ),
              ],
            );
          }),
        ),
      ),
    ];
  }

  List<Widget> _sectionInvestments(BuildContext context, AppStore store, List<Account> investments, bool hide) {
    final iconFor2 = {AccountKind.usStock: Icons.public, AccountKind.crypto: Icons.currency_bitcoin, AccountKind.phStock: Icons.domain};
    return [
      _sectionHeader(context, 'Investments', Icons.show_chart),
      GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.85,
        children: investments.map((a) {
          final value = store.investmentValue(a);
          final glyph = iconFor2[a.kind] ?? Icons.trending_up;
          return GlassCard(
            padding: const EdgeInsets.all(12),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AccountDetailScreen(accountId: a.id))),
            child: Stack(
              children: [
                Positioned(top: -4, right: -8, child: Icon(glyph, size: 56, color: Colors.white.withValues(alpha: 0.06))),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GlassIconBadge(icon: glyph, color: Theme.of(context).colorScheme.primary, size: 28),
                    const SizedBox(height: 8),
                    Text(a.name, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurface), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 6),
                    Text(hide ? '••••' : formatMoney(value, a.currency, showDecimals: false), style: const TextStyle(fontFamily: 'Lexend', fontWeight: FontWeight.w700, fontSize: 14)),
                    if (a.priceUpdatedAt != null) Text('Updated ${formatDate(a.priceUpdatedAt!)}', style: Theme.of(context).textTheme.labelSmall),
                  ],
                ),
              ],
            ),
          );
        }).toList(),
      ),
    ];
  }

  List<Widget> _sectionSimpleGrid(BuildContext context, AppStore store, String title, List<Account> accts, bool hide, IconData icon) {
    return [
      _sectionHeader(context, title, icon),
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.5,
        children: accts.map((a) {
          final bal = store.accountBalance(a.id);
          return GlassCard(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AccountDetailScreen(accountId: a.id))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  GlassIconBadge(icon: iconFor(a.icon), color: colorFromHex(a.color), size: 36),
                  const SizedBox(width: 8),
                  Expanded(child: Text(a.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleMedium)),
                ]),
                const Spacer(),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(hide ? '••••' : formatMoney(bal, a.currency), style: const TextStyle(fontFamily: 'Lexend', fontWeight: FontWeight.w700, fontSize: 16)),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    ];
  }

  Widget _sectionHeader(BuildContext context, String title, IconData icon) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 12),
      child: Row(children: [
        Icon(icon, size: 20, color: scheme.secondary),
        const SizedBox(width: 8),
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
      ]),
    );
  }
}

