import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/id.dart';
import '../../data/models/category.dart';
import '../../data/models/enums.dart';
import '../../state/app_store.dart';
import '../../widgets/common.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Categories'),
          bottom: const TabBar(tabs: [Tab(text: 'Expense'), Tab(text: 'Income')]),
        ),
        body: const TabBarView(children: [
          _CategoryList(kind: CategoryKind.expense),
          _CategoryList(kind: CategoryKind.income),
        ]),
      ),
    );
  }
}

class _CategoryList extends StatelessWidget {
  final CategoryKind kind;
  const _CategoryList({required this.kind});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final cats = store.data.categories.where((c) => c.kind == kind).toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return Scaffold(
      body: ReorderableListView(
        onReorder: (oldIndex, newIndex) {
          if (newIndex > oldIndex) newIndex--;
          final item = cats.removeAt(oldIndex);
          cats.insert(newIndex, item);
          for (var i = 0; i < cats.length; i++) {
            cats[i].sortOrder = i;
          }
          store.upsertCategory(cats[newIndex]);
        },
        children: cats.map((c) => ExpansionTile(
              key: ValueKey(c.id),
              leading: IconBadge(icon: c.icon, color: c.color, size: 36),
              title: Text(c.name, style: TextStyle(color: c.hidden ? Colors.grey : null)),
              trailing: PopupMenuButton<String>(
                onSelected: (v) => _handleCategoryAction(context, store, c, v),
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'rename', child: Text('Rename')),
                  PopupMenuItem(value: 'hide', child: Text(c.hidden ? 'Restore' : 'Hide')),
                  if (!c.builtIn) const PopupMenuItem(value: 'remove', child: Text('Remove')),
                  const PopupMenuItem(value: 'addsub', child: Text('Add subcategory')),
                ],
              ),
              children: [
                ...c.subcategories.map((s) => ListTile(
                      contentPadding: const EdgeInsets.only(left: 72, right: 16),
                      title: Text(s.name, style: TextStyle(color: s.hidden ? Colors.grey : null)),
                      trailing: PopupMenuButton<String>(
                        onSelected: (v) => _handleSubAction(context, store, c, s, v),
                        itemBuilder: (_) => [
                          const PopupMenuItem(value: 'rename', child: Text('Rename')),
                          PopupMenuItem(value: 'hide', child: Text(s.hidden ? 'Restore' : 'Hide')),
                          const PopupMenuItem(value: 'remove', child: Text('Remove')),
                        ],
                      ),
                    )),
              ],
            )).toList(),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addCategory(context, store),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _addCategory(BuildContext context, AppStore store) async {
    final name = await _promptText(context, 'New category');
    if (name == null || name.isEmpty) return;
    store.upsertCategory(Category(id: newId(), name: name, kind: kind, icon: kind == CategoryKind.expense ? 'other' : 'other'));
  }

  void _handleCategoryAction(BuildContext context, AppStore store, Category c, String action) async {
    if (action == 'rename') {
      final name = await _promptText(context, 'Rename category', initial: c.name);
      if (name != null && name.isNotEmpty) {
        c.name = name;
        store.upsertCategory(c);
      }
    } else if (action == 'hide') {
      c.hidden = !c.hidden;
      store.upsertCategory(c);
    } else if (action == 'remove') {
      store.removeCategory(c.id);
    } else if (action == 'addsub') {
      final name = await _promptText(context, 'New subcategory');
      if (name != null && name.isNotEmpty) {
        c.subcategories.add(Subcategory(id: newId(), name: name, sortOrder: c.subcategories.length));
        store.upsertCategory(c);
      }
    }
  }

  void _handleSubAction(BuildContext context, AppStore store, Category c, Subcategory s, String action) async {
    if (action == 'rename') {
      final name = await _promptText(context, 'Rename subcategory', initial: s.name);
      if (name != null && name.isNotEmpty) {
        s.name = name;
        store.upsertCategory(c);
      }
    } else if (action == 'hide') {
      s.hidden = !s.hidden;
      store.upsertCategory(c);
    } else if (action == 'remove') {
      c.subcategories.remove(s);
      store.upsertCategory(c);
    }
  }

  Future<String?> _promptText(BuildContext context, String title, {String? initial}) {
    final ctrl = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: TextField(controller: ctrl, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, ctrl.text.trim()), child: const Text('Save')),
        ],
      ),
    );
  }
}
