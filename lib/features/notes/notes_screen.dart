import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../core/utils/id.dart';
import '../../data/models/note_shopping_warranty.dart';
import '../../state/app_store.dart';
import '../../widgets/common.dart';

class NotesScreen extends StatelessWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final notes = store.data.notes.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return Scaffold(
      appBar: AppBar(title: const Text('Notes')),
      body: notes.isEmpty
          ? const EmptyState(icon: Icons.note_outlined, message: 'No notes yet')
          : ListView(
              children: notes.map((n) => Dismissible(
                    key: ValueKey(n.id),
                    background: Container(color: Colors.green, alignment: Alignment.centerLeft, padding: const EdgeInsets.only(left: 16), child: const Icon(Icons.check, color: Colors.white)),
                    secondaryBackground: Container(color: Colors.red, alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 16), child: const Icon(Icons.delete, color: Colors.white)),
                    confirmDismiss: (dir) async {
                      if (dir == DismissDirection.startToEnd) {
                        n.complete = !n.complete;
                        store.upsertNote(n);
                        return false;
                      }
                      return true;
                    },
                    onDismissed: (_) => store.removeNote(n.id),
                    child: ListTile(
                      leading: Icon(n.complete ? Icons.check_circle : Icons.radio_button_unchecked, color: n.complete ? Colors.green : null),
                      title: Text(n.title, style: TextStyle(decoration: n.complete ? TextDecoration.lineThrough : null)),
                      subtitle: Text([n.kind.name, if (n.dueDate != null) formatDate(n.dueDate!)].join(' · ')),
                      onTap: () => _editNote(context, store, n),
                    ),
                  )).toList(),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _editNote(context, store, null),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _editNote(BuildContext context, AppStore store, AppNote? existing) {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final detailsCtrl = TextEditingController(text: existing?.details ?? '');
    NoteKind kind = existing?.kind ?? NoteKind.expense;
    DateTime? due = existing?.dueDate;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => StatefulBuilder(builder: (context, setState) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 16, right: 16, top: 16),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SegmentedButton<NoteKind>(
                  segments: const [
                    ButtonSegment(value: NoteKind.expense, label: Text('Expense')),
                    ButtonSegment(value: NoteKind.shopping, label: Text('Shopping')),
                    ButtonSegment(value: NoteKind.reminder, label: Text('Reminder')),
                  ],
                  selected: {kind},
                  onSelectionChanged: (s) => setState(() => kind = s.first),
                ),
                const SizedBox(height: 12),
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
                const SizedBox(height: 12),
                TextField(controller: detailsCtrl, decoration: const InputDecoration(labelText: 'Details'), maxLines: 2),
                ListTile(
                  title: Text(due == null ? 'Due date (optional)' : formatDate(due!)),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final d = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(2000), lastDate: DateTime(2100));
                    if (d != null) setState(() => due = d);
                  },
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      final note = existing ?? AppNote(id: newId(), kind: kind, title: '');
                      note.kind = kind;
                      note.title = titleCtrl.text.trim().isEmpty ? 'Note' : titleCtrl.text.trim();
                      note.details = detailsCtrl.text.isEmpty ? null : detailsCtrl.text;
                      note.dueDate = due;
                      store.upsertNote(note);
                      Navigator.pop(context);
                    },
                    child: const Text('Save'),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      }),
    );
  }
}
