import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../state/app_store.dart';
import '../../widgets/common.dart';
import 'installment_detail_screen.dart';
import 'installment_form_screen.dart';

class InstallmentsScreen extends StatelessWidget {
  const InstallmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final plans = store.data.installmentPlans.where((p) => !p.archived).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Installments')),
      body: plans.isEmpty
          ? const EmptyState(icon: Icons.credit_card, message: 'No installment plans yet')
          : ListView(
              padding: const EdgeInsets.all(16),
              children: plans.map((p) {
                final card = store.accountById(p.cardAccountId);
                final progress = p.financedAmount <= 0 ? 0.0 : (p.amountPaid / p.financedAmount).clamp(0, 1).toDouble();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: CardBox(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => InstallmentDetailScreen(planId: p.id))),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text(card?.name ?? '', style: const TextStyle(color: Colors.grey)),
                        const SizedBox(height: 8),
                        ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: progress)),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Remaining: ${formatMoney(p.remainingBalance, card?.currency ?? '')}'),
                            if (p.nextDue != null) Text('Next: ${formatDate(p.nextDue!.dueDate)}'),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const InstallmentFormScreen())),
        child: const Icon(Icons.add),
      ),
    );
  }
}
