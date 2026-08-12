import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../core/utils/id.dart';
import '../../data/models/note_shopping_warranty.dart';
import '../../state/app_store.dart';
import '../../widgets/common.dart';
import 'shopping_list_detail_screen.dart';

class ShoppingScreen extends StatelessWidget {
  const ShoppingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final lists = store.data.shoppingLists.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return Scaffold(
      appBar: AppBar(title: const Text('Shopping Lists')),
      body: lists.isEmpty
          ? const EmptyState(icon: Icons.shopping_cart_outlined, message: 'No shopping lists yet')
          : ListView(
              padding: const EdgeInsets.all(16),
              children: lists.map((l) {
                final done = l.items.where((i) => i.complete).length;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: CardBox(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ShoppingListDetailScreen(listId: l.id))),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                              Text('$done / ${l.items.length} purchased', style: const TextStyle(color: Colors.grey)),
                            ],
                          ),
                        ),
                        Text(formatMoney(l.estimatedTotal, store.data.settings.baseCurrency)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final ctrl = TextEditingController();
          final name = await showDialog<String>(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('New list'),
              content: TextField(controller: ctrl, autofocus: true),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                FilledButton(onPressed: () => Navigator.pop(context, ctrl.text.trim()), child: const Text('Create')),
              ],
            ),
          );
          if (name != null && name.isNotEmpty) {
            store.upsertShoppingList(ShoppingListModel(id: newId(), name: name));
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
