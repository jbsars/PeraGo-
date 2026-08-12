import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/enums.dart';
import '../../state/app_store.dart';
import '../../widgets/common.dart';
import 'contacts_screen.dart';
import 'split_bill_detail_screen.dart';
import 'split_bill_form_screen.dart';

class SplittingScreen extends StatelessWidget {
  const SplittingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Bill Splitting'),
          bottom: const TabBar(tabs: [Tab(text: 'Splits'), Tab(text: 'Balances')]),
          actions: [
            IconButton(icon: const Icon(Icons.people), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ContactsScreen()))),
          ],
        ),
        body: const TabBarView(children: [_SplitList(), _BalancesList()]),
        floatingActionButton: FloatingActionButton(
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SplitBillFormScreen())),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}

class _SplitList extends StatelessWidget {
  const _SplitList();

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final splits = store.data.splitBills.toList()..sort((a, b) => b.date.compareTo(a.date));
    if (splits.isEmpty) {
      return const EmptyState(icon: Icons.receipt_long_outlined, message: 'No shared bills yet');
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: splits.map((s) {
        final unsettled = s.participants.where((p) => !p.settled && !p.isMe).length;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: CardBox(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SplitBillDetailScreen(splitId: s.id))),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text('${formatDate(s.date)} · ${s.paidBy == SplitPaidBy.me ? 'You paid' : 'Paid by other'}', style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(formatMoney(s.totalAmount, s.currency), style: const TextStyle(fontWeight: FontWeight.bold)),
                    if (unsettled > 0) Text('$unsettled unsettled', style: const TextStyle(color: Colors.orange, fontSize: 12)),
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

class _BalancesList extends StatelessWidget {
  const _BalancesList();

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final balances = <String, Map<String, double>>{};
    for (final s in store.data.splitBills) {
      if (s.paidBy == SplitPaidBy.me) {
        for (final p in s.participants.where((p) => !p.isMe && !p.settled)) {
          final key = p.contactId!;
          balances.putIfAbsent(key, () => {});
          balances[key]![s.currency] = (balances[key]![s.currency] ?? 0) + p.share;
        }
      } else if (s.paidByContactId != null) {
        final mine = s.participants.where((p) => p.isMe && !p.settled).toList();
        if (mine.isNotEmpty) {
          final key = s.paidByContactId!;
          balances.putIfAbsent(key, () => {});
          balances[key]![s.currency] = (balances[key]![s.currency] ?? 0) - mine.first.share;
        }
      }
    }
    if (balances.isEmpty) {
      return const EmptyState(icon: Icons.balance, message: 'Everyone is settled up');
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: balances.entries.map((entry) {
        final contact = store.contactById(entry.key);
        return CardBox(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(contact?.name ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.bold)),
              ...entry.value.entries.map((c) => Text(
                    c.value >= 0 ? 'Owes you ${formatMoney(c.value, c.key)}' : 'You owe ${formatMoney(-c.value, c.key)}',
                    style: TextStyle(color: c.value >= 0 ? Colors.green : Colors.redAccent),
                  )),
            ],
          ),
        );
      }).toList().expand((w) => [w, const SizedBox(height: 8)]).toList(),
    );
  }
}
