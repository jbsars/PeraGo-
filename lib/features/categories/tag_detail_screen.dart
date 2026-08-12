import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../state/app_store.dart';
import '../../widgets/common.dart';
import '../transactions/transaction_detail_screen.dart';

class TagDetailScreen extends StatelessWidget {
  final String tagId;
  const TagDetailScreen({super.key, required this.tagId});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final tag = store.tagById(tagId);
    final txs = store.liveTransactions.where((t) => t.tags.contains(tagId)).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final total = txs.fold(0.0, (s, t) => s + t.amount);
    return Scaffold(
      appBar: AppBar(title: Text(tag?.name ?? 'Tag')),
      body: txs.isEmpty
          ? const EmptyState(icon: Icons.label_outline, message: 'No transactions with this tag yet')
          : ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('Total: ${formatMoney(total, store.data.settings.baseCurrency)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                ),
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
}
