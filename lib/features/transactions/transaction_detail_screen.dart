import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/enums.dart';
import '../../data/models/transaction.dart';
import '../../state/app_store.dart';
import '../../widgets/common.dart';
import 'add_transaction_screen.dart';

class TransactionDetailScreen extends StatelessWidget {
  final Tx tx;
  const TransactionDetailScreen({super.key, required this.tx});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final account = store.accountById(tx.accountId);
    final toAccount = store.accountById(tx.toAccountId);
    final category = store.categoryById(tx.categoryId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction'),
        actions: [
          if (![TxType.balanceAdjustment].contains(tx.type))
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => AddTransactionScreen(type: tx.type, existing: tx),
              )),
            ),
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'duplicate') {
                await store.duplicateTransaction(tx);
                if (context.mounted) Navigator.pop(context);
              } else if (v == 'delete') {
                await store.softDeleteTransaction(tx.id);
                if (context.mounted) Navigator.pop(context);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'duplicate', child: Text('Duplicate')),
              PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Text(
              formatMoney(tx.amount, tx.currency),
              style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
            ),
          ),
          Center(child: Text(tx.type.name)),
          const SizedBox(height: 24),
          CardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _row('Date', formatDateTime(tx.date)),
                if (account != null) _row('Account', account.name),
                if (toAccount != null) _row('To account', toAccount.name),
                if (category != null) _row('Category', category.name),
                if (tx.note != null && tx.note!.isNotEmpty) _row('Note', tx.note!),
                if (tx.tags.isNotEmpty)
                  _row('Tags', tx.tags.map((id) => store.tagById(id)?.name ?? id).join(', ')),
                if (tx.cashbackAmount != null) _row('Cashback', tx.cashbackAmount!.toStringAsFixed(2)),
                if (tx.grossAmount != null) _row('Gross amount', tx.grossAmount!.toStringAsFixed(2)),
                if (tx.withholdingTax != null) _row('Withholding tax', tx.withholdingTax!.toStringAsFixed(2)),
                if (tx.principalPortion != null) _row('Principal', tx.principalPortion!.toStringAsFixed(2)),
                if (tx.interestPortion != null) _row('Interest', tx.interestPortion!.toStringAsFixed(2)),
                if (tx.originalAmount != null)
                  _row('Original amount', '${tx.originalAmount!.toStringAsFixed(2)} ${tx.originalCurrency ?? ''}'),
              ],
            ),
          ),
          if (tx.isSplit) ...[
            const SizedBox(height: 16),
            const Text('Splits', style: TextStyle(fontWeight: FontWeight.bold)),
            ...tx.splits.map((s) => ListTile(
                  title: Text(store.categoryById(s.categoryId)?.name ?? 'Uncategorized'),
                  trailing: Text(s.amount.toStringAsFixed(2)),
                )),
          ],
          if (tx.imageUris.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text('Attachments', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: tx.imageUris
                  .map((p) => ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(File(p), width: 72, height: 72, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(Icons.broken_image)),
                      ))
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Colors.grey)),
            Flexible(child: Text(value, textAlign: TextAlign.right)),
          ],
        ),
      );
}
