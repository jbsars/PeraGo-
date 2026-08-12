import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../core/utils/id.dart';
import '../../data/models/note_shopping_warranty.dart';
import '../../state/app_store.dart';

class ShoppingListDetailScreen extends StatelessWidget {
  final String listId;
  const ShoppingListDetailScreen({super.key, required this.listId});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final list = store.data.shoppingLists.where((l) => l.id == listId).firstOrNull;
    if (list == null) return const Scaffold(body: Center(child: Text('Not found')));

    return Scaffold(
      appBar: AppBar(
        title: Text(list.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              store.removeShoppingList(list.id);
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('Estimated total: ${formatMoney(list.estimatedTotal, store.data.settings.baseCurrency)}', style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: ListView(
              children: list.items.map((item) => ListTile(
                    leading: Checkbox(
                      value: item.complete,
                      onChanged: (v) {
                        item.complete = v ?? false;
                        store.upsertShoppingList(list);
                      },
                    ),
                    title: Text(item.name, style: TextStyle(decoration: item.complete ? TextDecoration.lineThrough : null)),
                    subtitle: Text('${item.quantity} x ${item.unitPrice.toStringAsFixed(2)}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () {
                        list.items.remove(item);
                        store.upsertShoppingList(list);
                      },
                    ),
                  )).toList(),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addItem(context, store, list),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _addItem(BuildContext context, AppStore store, ShoppingListModel list) {
    final nameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '1');
    final priceCtrl = TextEditingController(text: '0');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('New item'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Item name')),
            TextField(controller: qtyCtrl, decoration: const InputDecoration(labelText: 'Quantity'), keyboardType: TextInputType.number),
            TextField(controller: priceCtrl, decoration: const InputDecoration(labelText: 'Unit price'), keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (nameCtrl.text.trim().isNotEmpty) {
                list.items.add(ShoppingItem(
                  id: newId(),
                  name: nameCtrl.text.trim(),
                  quantity: double.tryParse(qtyCtrl.text) ?? 1,
                  unitPrice: double.tryParse(priceCtrl.text) ?? 0,
                ));
                store.upsertShoppingList(list);
              }
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
