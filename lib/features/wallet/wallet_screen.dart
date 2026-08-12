import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/account.dart';
import '../../data/models/enums.dart';
import '../../state/app_store.dart';
import '../../widgets/common.dart';
import 'account_detail_screen.dart';
import 'account_form_screen.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  bool _grid = false;
  bool _hideBalances = false;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final accounts = store.activeAccounts;
    final grouped = <String, List<Account>>{};
    for (final a in accounts) {
      final key = a.group ?? _defaultGroupLabel(a.kind);
      grouped.putIfAbsent(key, () => []).add(a);
    }
    _hideBalances = store.data.settings.balancesHidden;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Wallet'),
        actions: [
          IconButton(
            icon: Icon(_hideBalances ? Icons.visibility_off : Icons.visibility),
            onPressed: () => store.updateSettings((s) {
              s.balancesHidden = !s.balancesHidden;
              return s;
            }),
          ),
          IconButton(
            icon: Icon(_grid ? Icons.view_list : Icons.grid_view),
            onPressed: () => setState(() => _grid = !_grid),
          ),
        ],
      ),
      body: accounts.isEmpty
          ? EmptyState(
              icon: Icons.account_balance_wallet_outlined,
              message: 'No accounts yet. Add your first account to start tracking your money.',
              actionLabel: 'Add Account',
              onAction: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AccountFormScreen())),
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: 96),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: CardBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Net Worth', style: TextStyle(color: Colors.grey)),
                        Text(
                          _hideBalances ? '••••••' : formatMoney(store.netWorth(), store.data.settings.baseCurrency),
                          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
                for (final entry in grouped.entries) ...[
                  SectionHeader(title: entry.key),
                  _grid ? _gridSection(entry.value) : _listSection(entry.value),
                ],
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AccountFormScreen())),
        icon: const Icon(Icons.add),
        label: const Text('Account'),
      ),
    );
  }

  String _defaultGroupLabel(AccountKind k) {
    switch (k) {
      case AccountKind.cash:
      case AccountKind.debit:
      case AccountKind.bank:
      case AccountKind.ewallet:
        return 'Cash & Bank';
      case AccountKind.creditCard:
        return 'Credit Cards';
      case AccountKind.loan:
        return 'Loans';
      case AccountKind.asset:
        return 'Assets';
      case AccountKind.usStock:
      case AccountKind.phStock:
      case AccountKind.crypto:
        return 'Investments';
    }
  }

  Widget _listSection(List<Account> accounts) {
    final store = context.read<AppStore>();
    return Column(
      children: accounts.map((a) {
        final bal = store.accountBalance(a.id);
        final displayBal = a.isCreditCard && !a.showUsedCreditInWallet ? store.availableCredit(a) : bal;
        return ListTile(
          leading: IconBadge(icon: a.icon, color: a.color),
          title: Text(a.name),
          subtitle: a.isCreditCard
              ? Text('${(store.creditUtilization(a) * 100).toStringAsFixed(0)}% used')
              : Text(a.currency),
          trailing: Text(
            _hideBalances ? '••••' : formatMoney(displayBal, a.currency),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: (a.isLiabilityInWallet ? displayBal > 0 : displayBal < 0) ? Colors.redAccent : null,
            ),
          ),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AccountDetailScreen(accountId: a.id))),
        );
      }).toList(),
    );
  }

  Widget _gridSection(List<Account> accounts) {
    final store = context.read<AppStore>();
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.4,
      children: accounts.map((a) {
        final bal = store.accountBalance(a.id);
        return CardBox(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AccountDetailScreen(accountId: a.id))),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconBadge(icon: a.icon, color: a.color, size: 32),
              const Spacer(),
              Text(a.name, maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(_hideBalances ? '••••' : formatMoney(bal, a.currency), style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        );
      }).toList(),
    );
  }
}

extension on Account {
  bool get isLiabilityInWallet => kind == AccountKind.creditCard || kind == AccountKind.loan;
}
