import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/local_store.dart';
import '../../state/app_store.dart';

class ProfilesScreen extends StatelessWidget {
  const ProfilesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    return Scaffold(
      appBar: AppBar(title: const Text('Profiles')),
      body: ListView(
        children: [
          ...store.profiles.map((p) => ListTile(
                leading: CircleAvatar(child: Text(p.name.isNotEmpty ? p.name[0].toUpperCase() : '?')),
                title: Text(p.name),
                trailing: p.id == store.activeProfileId
                    ? const Icon(Icons.check_circle, color: Colors.green)
                    : PopupMenuButton<String>(
                        onSelected: (v) {
                          if (v == 'switch') store.switchProfile(p.id);
                          if (v == 'rename') _rename(context, store, p.id, p.name);
                          if (v == 'delete') _confirmDelete(context, store, p.id);
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'switch', child: Text('Switch to')),
                          PopupMenuItem(value: 'rename', child: Text('Rename')),
                          PopupMenuItem(value: 'delete', child: Text('Delete')),
                        ],
                      ),
                onTap: p.id == store.activeProfileId ? () => _rename(context, store, p.id, p.name) : () => store.switchProfile(p.id),
              )),
          if (store.profiles.length < LocalStore.maxProfiles)
            ListTile(
              leading: const Icon(Icons.add),
              title: const Text('Add profile'),
              onTap: () async {
                final ctrl = TextEditingController();
                final name = await showDialog<String>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('New profile'),
                    content: TextField(controller: ctrl, autofocus: true),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                      FilledButton(onPressed: () => Navigator.pop(context, ctrl.text.trim()), child: const Text('Create')),
                    ],
                  ),
                );
                if (name != null && name.isNotEmpty) store.createProfile(name);
              },
            ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('You can keep up to 4 separate local profiles, each with its own accounts, transactions, budgets, and settings.', style: TextStyle(color: Colors.grey, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  void _rename(BuildContext context, AppStore store, String id, String current) async {
    final ctrl = TextEditingController(text: current);
    final name = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Rename profile'),
        content: TextField(controller: ctrl, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, ctrl.text.trim()), child: const Text('Save')),
        ],
      ),
    );
    if (name != null && name.isNotEmpty) store.renameProfile(id, name);
  }

  void _confirmDelete(BuildContext context, AppStore store, String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete profile'),
        content: const Text('This permanently deletes all data in this profile. This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed == true) store.deleteProfile(id);
  }
}
