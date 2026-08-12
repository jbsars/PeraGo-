import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/enums.dart';
import '../../state/app_store.dart';
import '../../widgets/tarceipt_widget.dart';

class TarceiptScreen extends StatefulWidget {
  final String debtId;
  const TarceiptScreen({super.key, required this.debtId});

  @override
  State<TarceiptScreen> createState() => _TarceiptScreenState();
}

class _TarceiptScreenState extends State<TarceiptScreen> {
  final _key = GlobalKey();

  Future<void> _share() async {
    final bytes = await captureWidgetAsPng(_key);
    if (bytes == null) return;
    await SharePlus.instance.share(ShareParams(
      files: [XFile.fromData(bytes, name: 'tarceipt.png', mimeType: 'image/png')],
      text: 'Tarceipt from PeraGo',
    ));
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final debt = store.data.debts.where((d) => d.id == widget.debtId).firstOrNull;
    if (debt == null) return const Scaffold(body: Center(child: Text('Not found')));
    final isReceivable = debt.direction == DebtDirection.receivable;

    return Scaffold(
      appBar: AppBar(title: const Text('Tarceipt'), actions: [IconButton(icon: const Icon(Icons.ios_share), onPressed: _share)]),
      body: Center(
        child: RepaintBoundary(
          key: _key,
          child: TarceiptWidget(
            title: isReceivable ? 'Amount Owed To You' : 'Amount You Owe',
            partyName: debt.personName,
            totalLabel: 'Total',
            totalAmount: formatMoney(isReceivable ? debt.totalToCollect : debt.totalBorrowedOrAdvanced, debt.currency),
            lines: debt.entries
                .map((e) => TarceiptLine(
                      e.isBorrowingOrAdvance ? 'Borrowed' : (isReceivable ? 'Collected' : 'Paid'),
                      formatDate(e.date),
                      formatMoney(e.amount, debt.currency),
                    ))
                .toList(),
            remainingLabel: 'Remaining',
            remainingAmount: formatMoney(debt.outstandingBalance, debt.currency),
          ),
        ),
      ),
    );
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
