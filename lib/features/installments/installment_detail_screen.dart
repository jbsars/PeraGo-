import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../state/app_store.dart';
import '../../widgets/common.dart';
import '../../widgets/pickers.dart';

class InstallmentDetailScreen extends StatelessWidget {
  final String planId;
  const InstallmentDetailScreen({super.key, required this.planId});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final plan = store.data.installmentPlans.where((p) => p.id == planId).firstOrNull;
    if (plan == null) return const Scaffold(body: Center(child: Text('Not found')));
    final card = store.accountById(plan.cardAccountId);

    return Scaffold(
      appBar: AppBar(
        title: Text(plan.title),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'archive') {
                plan.archived = true;
                store.upsertInstallmentPlan(plan);
                Navigator.pop(context);
              } else if (v == 'delete') {
                store.removeInstallmentPlan(plan.id);
                Navigator.pop(context);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'archive', child: Text('Archive')),
              PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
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
                Text('Financed: ${formatMoney(plan.financedAmount, card?.currency ?? '')}'),
                Text('Paid: ${formatMoney(plan.amountPaid, card?.currency ?? '')}'),
                Text('Remaining: ${formatMoney(plan.remainingBalance, card?.currency ?? '')}'),
                if (plan.nextDue != null) Text('Next due: ${formatDate(plan.nextDue!.dueDate)}'),
                Text('Final due: ${formatDate(plan.finalDueDate)}'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('Schedule', style: TextStyle(fontWeight: FontWeight.bold)),
          ...plan.payments.map((p) {
            final overdue = !p.paid && p.dueDate.isBefore(DateTime.now());
            return ListTile(
              leading: Icon(
                p.paid ? Icons.check_circle : (overdue ? Icons.error_outline : Icons.schedule),
                color: p.paid ? Colors.green : (overdue ? Colors.redAccent : Colors.grey),
              ),
              title: Text('#${p.installmentNumber} · ${formatDate(p.dueDate)}'),
              subtitle: Text(p.paid ? 'Paid ${p.paidDate != null ? formatDate(p.paidDate!) : ''}' : (overdue ? 'Overdue' : 'Upcoming')),
              trailing: Text(formatMoney(p.amount, card?.currency ?? '')),
              onTap: p.paid
                  ? null
                  : () async {
                      final others = store.activeAccounts.where((a) => !a.isCreditCard).toList();
                      final from = await showAccountPicker(context, others, title: 'Pay from');
                      if (from != null) {
                        await store.payInstallment(payment: p, plan: plan, fromAccountId: from.id, currency: card?.currency ?? from.currency);
                      }
                    },
            );
          }),
        ],
      ),
    );
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
