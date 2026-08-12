import 'package:flutter/material.dart';

import '../data/models/account.dart';
import '../data/models/category.dart';
import '../data/models/enums.dart';
import '../data/models/tag.dart';
import '../state/app_store.dart';
import 'common.dart';

Future<Account?> showAccountPicker(BuildContext context, List<Account> accounts, {String? title}) {
  return showModalBottomSheet<Account>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (_) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title ?? 'Choose account', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: accounts.length,
                itemBuilder: (_, i) {
                  final a = accounts[i];
                  return ListTile(
                    leading: IconBadge(icon: a.icon, color: a.color, size: 36),
                    title: Text(a.name),
                    subtitle: Text(a.currency),
                    onTap: () => Navigator.pop(context, a),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class CategoryPick {
  final Category category;
  final Subcategory? subcategory;
  CategoryPick(this.category, this.subcategory);
}

Future<CategoryPick?> showCategoryPicker(BuildContext context, AppStore store, CategoryKind kind) {
  final cats = store.categoriesOf(kind);
  return showModalBottomSheet<CategoryPick>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (_) => SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text('Choose category', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: cats.length,
                itemBuilder: (_, i) {
                  final c = cats[i];
                  return ExpansionTile(
                    leading: IconBadge(icon: c.icon, color: c.color, size: 36),
                    title: Text(c.name),
                    onExpansionChanged: c.subcategories.isEmpty
                        ? (_) => Navigator.pop(context, CategoryPick(c, null))
                        : null,
                    children: c.subcategories
                        .where((s) => !s.hidden)
                        .map((s) => ListTile(
                              contentPadding: const EdgeInsets.only(left: 72, right: 16),
                              title: Text(s.name),
                              onTap: () => Navigator.pop(context, CategoryPick(c, s)),
                            ))
                        .toList()
                      ..insert(
                        0,
                        ListTile(
                          contentPadding: const EdgeInsets.only(left: 72, right: 16),
                          title: Text('All of ${c.name}', style: const TextStyle(fontStyle: FontStyle.italic)),
                          onTap: () => Navigator.pop(context, CategoryPick(c, null)),
                        ),
                      ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<List<String>?> showTagPicker(BuildContext context, AppStore store, List<String> selected) {
  final chosen = {...selected};
  return showModalBottomSheet<List<String>>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (_) => StatefulBuilder(
      builder: (context, setState) {
        final tags = store.data.tags.where((t) => !t.archived).toList();
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Tags', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: tags.map((Tag t) {
                    final sel = chosen.contains(t.id);
                    return FilterChip(
                      label: Text(t.name),
                      selected: sel,
                      onSelected: (v) => setState(() => v ? chosen.add(t.id) : chosen.remove(t.id)),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context, chosen.toList()),
                    child: const Text('Done'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
