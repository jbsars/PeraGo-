import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../state/app_store.dart';
import '../../widgets/common.dart';

class RecentlyDeletedScreen extends StatelessWidget {
  const RecentlyDeletedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final items = store.recentlyDeleted;
    return Scaffold(
      appBar: AppBar(title: const Text('Recently Deleted')),
      body: items.isEmpty
          ? const EmptyState(icon: Icons.delete_outline, message: 'Nothing here right now')
          : ListView(
              children: items.map((t) => ListTile(
                    title: Text(store.categoryById(t.categoryId)?.name ?? t.type.name),
                    subtitle: Text('Deleted ${formatDate(t.deletedAt!)}'),
                    trailing: Text(formatMoney(t.amount, t.currency)),
                    onTap: () => store.restoreTransaction(t.id),
                    onLongPress: () => store.permanentlyDeleteTransaction(t.id),
                  )).toList(),
            ),
    );
  }
}
