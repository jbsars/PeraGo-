import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/enums.dart';
import '../../state/app_store.dart';
import '../../widgets/common.dart';
import 'debt_detail_screen.dart';
import 'debt_form_screen.dart';

class DebtsScreen extends StatelessWidget {
  const DebtsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Debts & Receivables'),
          bottom: const TabBar(tabs: [Tab(text: 'I Owe'), Tab(text: 'Owed To Me')]),
        ),
        body: const TabBarView(children: [
          _DebtList(direction: DebtDirection.debt),
          _DebtList(direction: DebtDirection.receivable),
        ]),
      ),
    );
  }
}

class _DebtList extends StatelessWidget {
  final DebtDirection direction;
  const _DebtList({required this.direction});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final items = store.data.debts.where((d) => d.direction == direction && !d.closed).toList();
    return Scaffold(
      body: items.isEmpty
          ? EmptyState(icon: Icons.handshake_outlined, message: direction == DebtDirection.debt ? 'No debts recorded' : 'No receivables recorded')
          : ListView(
              padding: const EdgeInsets.all(16),
              children: items.map((d) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: CardBox(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DebtDetailScreen(debtId: d.id))),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Expanded(child: Text(d.personName, style: const TextStyle(fontWeight: FontWeight.bold))),
                            if (d.dueDate != null) Text(formatDate(d.dueDate!), style: const TextStyle(color: Colors.grey)),
                          ]),
                          const SizedBox(height: 8),
                          ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: d.progress)),
                          const SizedBox(height: 8),
                          Text('Outstanding: ${formatMoney(d.outstandingBalance, d.currency)}'),
                        ],
                      ),
                    ),
                  )).toList(),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DebtFormScreen(direction: direction))),
        child: const Icon(Icons.add),
      ),
    );
  }
}
