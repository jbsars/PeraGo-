import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/enums.dart';
import '../../state/app_store.dart';

const _labels = {
  HomeSection.summary: 'Income & spending summary',
  HomeSection.activityChart: 'Last 7 days chart',
  HomeSection.upcoming: 'Upcoming payments',
  HomeSection.cardDues: 'Credit card statement dues',
  HomeSection.forecast: '12-month forecast',
  HomeSection.budgets: 'Category budget progress',
  HomeSection.goals: 'Personal goals',
  HomeSection.debts: 'Debts & receivables',
  HomeSection.recent: 'Recent activity',
};

class HomeCustomizeScreen extends StatelessWidget {
  const HomeCustomizeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final sections = store.data.settings.homeSections;
    return Scaffold(
      appBar: AppBar(title: const Text('Customize Home')),
      body: ReorderableListView(
        onReorder: (oldIndex, newIndex) {
          if (newIndex > oldIndex) newIndex--;
          final item = sections.removeAt(oldIndex);
          sections.insert(newIndex, item);
          store.updateSettings((s) => s);
        },
        children: sections
            .map((c) => SwitchListTile(
                  key: ValueKey(c.section),
                  title: Text(_labels[c.section] ?? c.section.name),
                  value: c.visible,
                  onChanged: (v) {
                    c.visible = v;
                    store.updateSettings((s) => s);
                  },
                ))
            .toList(),
      ),
    );
  }
}
