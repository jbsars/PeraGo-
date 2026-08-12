import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../state/app_store.dart';
import '../../widgets/glass.dart';

class TarsiInsightCard extends StatelessWidget {
  final double income;
  final double expense;
  const TarsiInsightCard({super.key, required this.income, required this.expense});

  String _message(AppStore store) {
    final streak = store.data.streak.currentStreak;
    if (streak >= 3) return "You're on a $streak-day healthy money streak! Keep the momentum going.";
    if (expense > income && income > 0) return "You've spent more than you've earned this month — let's look at your budgets.";
    if (income == 0 && expense == 0) return "Log your first transaction and I'll start finding useful patterns for you.";
    final net = income - expense;
    if (net > 0) return "Nice! You're net positive by ${formatMoney(net, store.data.settings.baseCurrency)} this month.";
    return "Let's check in on your spending today.";
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    return MascotBubble(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const MascotAvatar(size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Text(_message(store), style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurface)),
          ),
        ],
      ),
    );
  }
}
