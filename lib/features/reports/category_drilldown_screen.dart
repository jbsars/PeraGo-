import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/enums.dart';
import '../../state/app_store.dart';
import '../transactions/transaction_detail_screen.dart';

class CategoryDrilldownScreen extends StatelessWidget {
  final String categoryId;
  final DateTime start;
  final DateTime end;
  const CategoryDrilldownScreen({super.key, required this.categoryId, required this.start, required this.end});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final cat = store.categoryById(categoryId);
    final txs = store.transactionsInRange(start, end).where((t) =>
        t.type == TxType.expense && (t.categoryId == categoryId || t.splits.any((s) => s.categoryId == categoryId))).toList();

    return Scaffold(
      appBar: AppBar(title: Text(cat?.name ?? 'Category')),
      body: ListView(
        children: txs.map((t) => ListTile(
              title: Text(t.note?.isNotEmpty == true ? t.note! : (cat?.name ?? '')),
              subtitle: Text(formatDate(t.date)),
              trailing: Text(formatMoney(t.amount, t.currency)),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TransactionDetailScreen(tx: t))),
            )).toList(),
      ),
    );
  }
}
