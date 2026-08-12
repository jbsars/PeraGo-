import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/id.dart';
import '../../data/models/tag.dart';
import '../../state/app_store.dart';
import '../../widgets/common.dart';
import 'tag_detail_screen.dart';

class TagsScreen extends StatelessWidget {
  const TagsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final tags = store.data.tags.where((t) => !t.archived).toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return Scaffold(
      appBar: AppBar(title: const Text('Tags')),
      body: tags.isEmpty
          ? const EmptyState(icon: Icons.label_outline, message: 'No tags yet')
          : ReorderableListView(
              onReorder: (o, n) {
                if (n > o) n--;
                final item = tags.removeAt(o);
                tags.insert(n, item);
                for (var i = 0; i < tags.length; i++) {
                  tags[i].sortOrder = i;
                  store.upsertTag(tags[i]);
                }
              },
              children: tags.map((t) => ListTile(
                    key: ValueKey(t.id),
                    leading: CircleAvatar(backgroundColor: Color(int.parse('FF${t.color.replaceFirst('#', '')}', radix: 16))),
                    title: Text(t.name),
                    trailing: PopupMenuButton<String>(
                      onSelected: (v) async {
                        if (v == 'rename') {
                          final ctrl = TextEditingController(text: t.name);
                          final name = await showDialog<String>(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text('Rename tag'),
                              content: TextField(controller: ctrl),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                                FilledButton(onPressed: () => Navigator.pop(context, ctrl.text.trim()), child: const Text('Save')),
                              ],
                            ),
                          );
                          if (name != null && name.isNotEmpty) {
                            t.name = name;
                            store.upsertTag(t);
                          }
                        } else if (v == 'archive') {
                          t.archived = true;
                          store.upsertTag(t);
                        } else if (v == 'delete') {
                          store.removeTag(t.id);
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'rename', child: Text('Rename')),
                        PopupMenuItem(value: 'archive', child: Text('Archive')),
                        PopupMenuItem(value: 'delete', child: Text('Delete')),
                      ],
                    ),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TagDetailScreen(tagId: t.id))),
                  )).toList(),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final ctrl = TextEditingController();
          final name = await showDialog<String>(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('New tag'),
              content: TextField(controller: ctrl, autofocus: true),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                FilledButton(onPressed: () => Navigator.pop(context, ctrl.text.trim()), child: const Text('Save')),
              ],
            ),
          );
          if (name != null && name.isNotEmpty) {
            store.upsertTag(Tag(id: newId(), name: name, sortOrder: store.data.tags.length));
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
