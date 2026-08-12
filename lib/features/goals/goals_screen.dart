import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../state/app_store.dart';
import '../../widgets/common.dart';
import 'goal_detail_screen.dart';
import 'goal_form_screen.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final goals = store.data.goals.where((g) => !g.archived).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Savings Goals')),
      body: goals.isEmpty
          ? const EmptyState(icon: Icons.flag_outlined, message: 'No goals yet. Start saving toward something.')
          : ListView(
              padding: const EdgeInsets.all(16),
              children: goals.map((g) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: CardBox(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => GoalDetailScreen(goalId: g.id))),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Expanded(child: Text(g.name, style: const TextStyle(fontWeight: FontWeight.bold))),
                            if (g.featuredOnHome) const Icon(Icons.star, size: 16, color: Colors.amber),
                          ]),
                          const SizedBox(height: 8),
                          ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: g.progress)),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('${formatMoney(g.currentAmount, g.currency)} / ${formatMoney(g.targetAmount, g.currency)}'),
                              Text('${(g.progress * 100).toStringAsFixed(0)}%'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )).toList(),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GoalFormScreen())),
        child: const Icon(Icons.add),
      ),
    );
  }
}
