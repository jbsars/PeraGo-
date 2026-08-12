import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/enums.dart';
import '../../state/app_store.dart';
import '../../widgets/common.dart';
import 'planned_form_screen.dart';
import 'recurring_form_screen.dart';

class UpcomingScreen extends StatelessWidget {
  const UpcomingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final planned = store.data.plannedItems.where((p) => !p.logged).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    final recurring = store.data.recurringSchedules.where((r) => r.active).toList();

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          SectionHeader(
            title: 'Planned',
            trailing: TextButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PlannedFormScreen())),
              child: const Text('Add'),
            ),
          ),
          if (planned.isEmpty)
            const Padding(padding: EdgeInsets.all(16), child: Text('No upcoming one-time items', style: TextStyle(color: Colors.grey)))
          else
            ...planned.map((p) => ListTile(
                  leading: Icon(p.kind == RecurrenceKind.expense ? Icons.remove_circle_outline : Icons.add_circle_outline),
                  title: Text(p.name),
                  subtitle: Text(formatDate(p.date)),
                  trailing: Text(formatMoney(p.amount, p.currency)),
                  onTap: () async {
                    final action = await showModalBottomSheet<String>(
                      context: context,
                      builder: (_) => SafeArea(
                        child: Wrap(children: [
                          ListTile(leading: const Icon(Icons.check), title: const Text('Log now'), onTap: () => Navigator.pop(context, 'log')),
                          ListTile(leading: const Icon(Icons.edit), title: const Text('Edit'), onTap: () => Navigator.pop(context, 'edit')),
                          ListTile(leading: const Icon(Icons.delete), title: const Text('Remove'), onTap: () => Navigator.pop(context, 'remove')),
                        ]),
                      ),
                    );
                    if (action == 'log') store.logPlannedItem(p);
                    if (action == 'remove') store.removePlannedItem(p.id);
                    if (action == 'edit' && context.mounted) {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => PlannedFormScreen(existing: p)));
                    }
                  },
                )),
          SectionHeader(
            title: 'Recurring',
            trailing: TextButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RecurringFormScreen())),
              child: const Text('Add'),
            ),
          ),
          if (recurring.isEmpty)
            const Padding(padding: EdgeInsets.all(16), child: Text('No recurring schedules', style: TextStyle(color: Colors.grey)))
          else
            ...recurring.map((r) => ListTile(
                  leading: Icon(r.kind == RecurrenceKind.expense ? Icons.remove_circle_outline : Icons.add_circle_outline),
                  title: Text(r.name),
                  subtitle: Text('${r.frequency.name} · next ${r.nextDueDate != null ? formatDate(r.nextDueDate!) : '-'}'),
                  trailing: Text(formatMoney(r.amount, r.currency)),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RecurringFormScreen(existing: r))),
                )),
        ],
      ),
    );
  }
}
