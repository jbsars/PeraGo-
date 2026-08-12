import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../core/utils/id.dart';
import '../../data/models/note_shopping_warranty.dart';
import '../../state/app_store.dart';
import '../../widgets/common.dart';

enum _WStatus { active, expiringSoon, expired }

_WStatus _statusOf(Warranty w) {
  final now = DateTime.now();
  if (w.warrantyEndDate.isBefore(now)) return _WStatus.expired;
  if (w.warrantyEndDate.difference(now).inDays <= 30) return _WStatus.expiringSoon;
  return _WStatus.active;
}

class WarrantyScreen extends StatelessWidget {
  const WarrantyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final items = store.data.warranties.toList()..sort((a, b) => a.warrantyEndDate.compareTo(b.warrantyEndDate));
    return Scaffold(
      appBar: AppBar(title: const Text('Warranty Tracker')),
      body: items.isEmpty
          ? const EmptyState(icon: Icons.verified_user_outlined, message: 'No warranties tracked yet')
          : ListView(
              children: items.map((w) {
                final status = _statusOf(w);
                final color = status == _WStatus.expired ? Colors.redAccent : (status == _WStatus.expiringSoon ? Colors.orange : Colors.green);
                final label = status == _WStatus.expired ? 'Expired' : (status == _WStatus.expiringSoon ? 'Expiring soon' : 'Active');
                return ListTile(
                  leading: Icon(Icons.verified_user, color: color),
                  title: Text(w.itemName),
                  subtitle: Text('${w.seller ?? ''} · Ends ${formatDate(w.warrantyEndDate)}'),
                  trailing: Text(label, style: TextStyle(color: color)),
                  onTap: () => _edit(context, store, w),
                );
              }).toList(),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _edit(context, store, null),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _edit(BuildContext context, AppStore store, Warranty? existing) {
    final nameCtrl = TextEditingController(text: existing?.itemName ?? '');
    final sellerCtrl = TextEditingController(text: existing?.seller ?? '');
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
    DateTime purchase = existing?.purchaseDate ?? DateTime.now();
    DateTime end = existing?.warrantyEndDate ?? DateTime.now().add(const Duration(days: 365));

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
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Item name')),
                TextField(controller: sellerCtrl, decoration: const InputDecoration(labelText: 'Seller')),
                ListTile(
                  title: Text('Purchase date: ${formatDate(purchase)}'),
                  onTap: () async {
                    final d = await showDatePicker(context: context, initialDate: purchase, firstDate: DateTime(2000), lastDate: DateTime(2100));
                    if (d != null) setState(() => purchase = d);
                  },
                ),
                ListTile(
                  title: Text('Warranty ends: ${formatDate(end)}'),
                  onTap: () async {
                    final d = await showDatePicker(context: context, initialDate: end, firstDate: DateTime(2000), lastDate: DateTime(2100));
                    if (d != null) setState(() => end = d);
                  },
                ),
                TextField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'Notes'), maxLines: 2),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      final w = existing ?? Warranty(id: newId(), itemName: '', purchaseDate: purchase, warrantyEndDate: end);
                      w.itemName = nameCtrl.text.trim().isEmpty ? 'Item' : nameCtrl.text.trim();
                      w.seller = sellerCtrl.text.isEmpty ? null : sellerCtrl.text;
                      w.purchaseDate = purchase;
                      w.warrantyEndDate = end;
                      w.notes = notesCtrl.text.isEmpty ? null : notesCtrl.text;
                      store.upsertWarranty(w);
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
