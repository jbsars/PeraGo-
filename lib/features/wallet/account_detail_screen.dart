import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/enums.dart';
import '../../state/app_store.dart';
import '../../widgets/common.dart';
import '../transactions/add_transaction_screen.dart';
import '../transactions/transaction_detail_screen.dart';
import 'account_form_screen.dart';

class AccountDetailScreen extends StatelessWidget {
  final String accountId;
  const AccountDetailScreen({super.key, required this.accountId});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final account = store.accountById(accountId);
    if (account == null) return const Scaffold(body: Center(child: Text('Account not found')));

    final balance = store.accountBalance(accountId);
    final txs = store.liveTransactions
        .where((t) => t.accountId == accountId || t.toAccountId == accountId)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    return Scaffold(
      appBar: AppBar(
        title: Text(account.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AccountFormScreen(existing: account))),
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'archive') store.archiveAccount(account.id, !account.archived);
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'archive', child: Text(account.archived ? 'Unarchive' : 'Archive')),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Column(
              children: [
                IconBadge(icon: account.icon, color: account.color, size: 56),
                const SizedBox(height: 12),
                Text(formatMoney(balance, account.currency), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                if (account.isCreditCard)
                  Text('Available: ${formatMoney(store.availableCredit(account), account.currency)}', style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _quickAction(context, Icons.remove_circle_outline, 'Expense', () => _addTx(context, TxType.expense, account.id)),
              _quickAction(context, Icons.add_circle_outline, 'Income', () => _addTx(context, TxType.income, account.id)),
              if (account.isCreditCard)
                _quickAction(context, Icons.payment, 'Pay Card', () => _payCard(context, account.id)),
            ],
          ),
          const SizedBox(height: 16),
          if (account.isCreditCard) _creditCardStats(context, store, account.id),
          if (account.isLoan) _loanStats(context, account),
          if (account.isInvestment) _investmentStats(context, account),
          const SizedBox(height: 8),
          const Divider(),
          SectionHeader(title: 'Activity'),
          if (txs.isEmpty)
            const EmptyState(icon: Icons.receipt_long, message: 'No activity yet')
          else
            ...txs.map((t) => ListTile(
                  title: Text(store.categoryById(t.categoryId)?.name ?? t.type.name),
                  subtitle: Text(formatDate(t.date)),
                  trailing: Text(formatMoney(t.amount, t.currency)),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TransactionDetailScreen(tx: t))),
                )),
        ],
      ),
    );
  }

  Widget _quickAction(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return Column(
      children: [
        IconButton.filledTonal(onPressed: onTap, icon: Icon(icon)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  void _addTx(BuildContext context, TxType type, String accountId) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => AddTransactionScreen(type: type)));
  }

  void _payCard(BuildContext context, String cardId) {
    final store = context.read<AppStore>();
    final others = store.activeAccounts.where((a) => a.id != cardId && !a.isCreditCard).toList();
    if (others.isEmpty) return;
    showDialog(
      context: context,
      builder: (_) {
        final amountCtrl = TextEditingController();
        String fromId = others.first.id;
        return StatefulBuilder(builder: (context, setState) {
          return AlertDialog(
            title: const Text('Pay credit card'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: fromId,
                  items: others.map((a) => DropdownMenuItem(value: a.id, child: Text(a.name))).toList(),
                  onChanged: (v) => setState(() => fromId = v ?? fromId),
                ),
                TextField(controller: amountCtrl, decoration: const InputDecoration(labelText: 'Amount'), keyboardType: TextInputType.number),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
              FilledButton(
                onPressed: () {
                  final amt = double.tryParse(amountCtrl.text) ?? 0;
                  if (amt > 0) {
                    store.payCreditCard(
                      fromAccountId: fromId,
                      cardAccountId: cardId,
                      amount: amt,
                      currency: store.accountById(cardId)!.currency,
                    );
                  }
                  Navigator.pop(context);
                },
                child: const Text('Pay'),
              ),
            ],
          );
        });
      },
    );
  }

  Widget _creditCardStats(BuildContext context, AppStore store, String cardId) {
    final a = store.accountById(cardId)!;
    final util = store.creditUtilization(a);
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Credit utilization: ${(util * 100).toStringAsFixed(0)}%'),
          const SizedBox(height: 8),
          ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: util, minHeight: 8)),
          const SizedBox(height: 8),
          Text('Statement date: day ${a.statementDay ?? '-'}'),
          Text('Payment due: day ${a.paymentDueDay ?? '-'}'),
        ],
      ),
    );
  }

  Widget _loanStats(BuildContext context, dynamic a) {
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Principal: ${a.principal?.toStringAsFixed(2) ?? '-'}'),
          Text('Interest rate: ${a.loanInterestRate?.toStringAsFixed(2) ?? '-'}%'),
          Text('Term: ${a.loanTermMonths ?? '-'} months'),
        ],
      ),
    );
  }

  Widget _investmentStats(BuildContext context, dynamic a) {
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Symbol: ${a.symbol ?? '-'}'),
          Text('Units: ${a.units ?? 0}'),
          Text('Last price: ${a.lastPrice?.toStringAsFixed(2) ?? '-'}'),
          if (a.priceUpdatedAt != null) Text('Updated: ${formatDate(a.priceUpdatedAt)}', style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}
