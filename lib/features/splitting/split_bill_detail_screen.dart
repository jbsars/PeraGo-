import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/enums.dart';
import '../../state/app_store.dart';
import '../../widgets/common.dart';
import '../../widgets/tarceipt_widget.dart';

class SplitBillDetailScreen extends StatefulWidget {
  final String splitId;
  const SplitBillDetailScreen({super.key, required this.splitId});

  @override
  State<SplitBillDetailScreen> createState() => _SplitBillDetailScreenState();
}

class _SplitBillDetailScreenState extends State<SplitBillDetailScreen> {
  final _key = GlobalKey();

  Future<void> _shareReminder() async {
    final bytes = await captureWidgetAsPng(_key);
    if (bytes == null) return;
    await SharePlus.instance.share(ShareParams(
      files: [XFile.fromData(bytes, name: 'payment_reminder.png', mimeType: 'image/png')],
      text: 'Payment reminder from PeraGo',
    ));
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final split = store.data.splitBills.where((s) => s.id == widget.splitId).firstOrNull;
    if (split == null) return const Scaffold(body: Center(child: Text('Not found')));

    return Scaffold(
      appBar: AppBar(
        title: Text(split.title),
        actions: [
          IconButton(icon: const Icon(Icons.ios_share), onPressed: _shareReminder),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'delete') {
                store.removeSplitBill(split.id);
                Navigator.pop(context);
              }
            },
            itemBuilder: (_) => const [PopupMenuItem(value: 'delete', child: Text('Delete'))],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total: ${formatMoney(split.totalAmount, split.currency)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                Text(split.paidBy == SplitPaidBy.me ? 'Paid by you' : 'Paid by ${store.contactById(split.paidByContactId)?.name ?? 'other'}'),
                Text(formatDate(split.date)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('Participants', style: TextStyle(fontWeight: FontWeight.bold)),
          ...split.participants.map((p) => ListTile(
                title: Text(p.isMe ? 'Me' : (store.contactById(p.contactId)?.name ?? 'Unknown')),
                subtitle: Text(p.settled ? 'Settled' : 'Unsettled'),
                trailing: Text(formatMoney(p.share, split.currency)),
                leading: Checkbox(
                  value: p.settled,
                  onChanged: (v) {
                    p.settled = v ?? false;
                    p.settledDate = v == true ? DateTime.now() : null;
                    store.upsertSplitBill(split);
                  },
                ),
              )),
          const SizedBox(height: 24),
          Center(
            child: Opacity(
              opacity: 0,
              child: RepaintBoundary(
                key: _key,
                child: TarceiptWidget(
                  title: 'Payment Reminder',
                  partyName: split.title,
                  totalLabel: 'Total',
                  totalAmount: formatMoney(split.totalAmount, split.currency),
                  lines: split.participants
                      .map((p) => TarceiptLine(p.isMe ? 'Me' : (store.contactById(p.contactId)?.name ?? 'Unknown'), p.settled ? 'Settled' : 'Unsettled', formatMoney(p.share, split.currency)))
                      .toList(),
                  remainingLabel: 'Unsettled total',
                  remainingAmount: formatMoney(
                    split.participants.where((p) => !p.settled && !p.isMe).fold(0.0, (s, p) => s + p.share),
                    split.currency,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
