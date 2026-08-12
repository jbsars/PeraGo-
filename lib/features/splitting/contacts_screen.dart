import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/id.dart';
import '../../data/models/tag.dart';
import '../../state/app_store.dart';
import '../../widgets/common.dart';

class ContactsScreen extends StatelessWidget {
  const ContactsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final contacts = store.data.contacts.where((c) => !c.archived).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Contacts')),
      body: contacts.isEmpty
          ? const EmptyState(icon: Icons.people_outline, message: 'No contacts yet')
          : ListView(
              children: contacts.map((c) => ListTile(
                    leading: CircleAvatar(child: Text(c.name.isNotEmpty ? c.name[0].toUpperCase() : '?')),
                    title: Text(c.name),
                    trailing: IconButton(
                      icon: const Icon(Icons.archive_outlined),
                      onPressed: () {
                        c.archived = true;
                        store.upsertContact(c);
                      },
                    ),
                  )).toList(),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final ctrl = TextEditingController();
          final name = await showDialog<String>(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('New contact'),
              content: TextField(controller: ctrl, autofocus: true),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                FilledButton(onPressed: () => Navigator.pop(context, ctrl.text.trim()), child: const Text('Save')),
              ],
            ),
          );
          if (name != null && name.isNotEmpty) {
            store.upsertContact(Contact(id: newId(), name: name));
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
