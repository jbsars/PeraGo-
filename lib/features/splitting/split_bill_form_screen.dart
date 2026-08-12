import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../core/utils/id.dart';
import '../../data/models/account.dart';
import '../../data/models/category.dart';
import '../../data/models/enums.dart';
import '../../data/models/split_bill.dart';
import '../../data/models/tag.dart';
import '../../state/app_store.dart';
import '../../widgets/pickers.dart';

class SplitBillFormScreen extends StatefulWidget {
  const SplitBillFormScreen({super.key});

  @override
  State<SplitBillFormScreen> createState() => _SplitBillFormScreenState();
}

class _SplitBillFormScreenState extends State<SplitBillFormScreen> {
  final _titleCtrl = TextEditingController();
  final _totalCtrl = TextEditingController();
  String _currency = 'PHP';
  DateTime _date = DateTime.now();
  SplitPaidBy _paidBy = SplitPaidBy.me;
  Contact? _paidByContact;
  Category? _category;
  Account? _linkedAccount;
  bool _recordExpense = true;
  final List<_ParticipantEntry> _participants = [_ParticipantEntry(isMe: true)];

  @override
  void initState() {
    super.initState();
    _currency = context.read<AppStore>().data.settings.baseCurrency;
  }

  void _splitEqually() {
    final total = double.tryParse(_totalCtrl.text) ?? 0;
    if (_participants.isEmpty) return;
    final each = total / _participants.length;
    setState(() {
      for (final p in _participants) {
        p.shareCtrl.text = each.toStringAsFixed(2);
      }
    });
  }

  void _save() {
    final store = context.read<AppStore>();
    final total = double.tryParse(_totalCtrl.text) ?? 0;
    String? linkedTxId;
    if (_paidBy == SplitPaidBy.me && _recordExpense && _linkedAccount != null) {
      store.logExpense(
        accountId: _linkedAccount!.id,
        amount: total,
        currency: _currency,
        categoryId: _category?.id,
        note: _titleCtrl.text,
      ).then((tx) {
        linkedTxId = tx.id;
      });
    }
    final split = SplitBill(
      id: newId(),
      title: _titleCtrl.text.trim().isEmpty ? 'Shared bill' : _titleCtrl.text.trim(),
      totalAmount: total,
      currency: _currency,
      date: _date,
      paidBy: _paidBy,
      paidByContactId: _paidBy == SplitPaidBy.other ? _paidByContact?.id : null,
      categoryId: _category?.id,
      linkedAccountId: _linkedAccount?.id,
      linkedTxId: linkedTxId,
      participants: _participants
          .map((p) => SplitParticipant(id: newId(), contactId: p.isMe ? null : p.contact?.id, share: double.tryParse(p.shareCtrl.text) ?? 0))
          .toList(),
    );
    store.upsertSplitBill(split);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    return Scaffold(
      appBar: AppBar(title: const Text('New Shared Bill'), actions: [IconButton(icon: const Icon(Icons.check), onPressed: _save)]),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(controller: _titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: TextField(controller: _totalCtrl, decoration: const InputDecoration(labelText: 'Total amount'), keyboardType: TextInputType.number),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _currency,
                items: kSupportedCurrencies.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) => setState(() => _currency = v ?? _currency),
              ),
            ),
          ]),
          const SizedBox(height: 12),
          SegmentedButton<SplitPaidBy>(
            segments: const [
              ButtonSegment(value: SplitPaidBy.me, label: Text('I paid')),
              ButtonSegment(value: SplitPaidBy.other, label: Text('Someone else paid')),
            ],
            selected: {_paidBy},
            onSelectionChanged: (s) => setState(() => _paidBy = s.first),
          ),
          if (_paidBy == SplitPaidBy.other)
            ListTile(
              title: Text(_paidByContact?.name ?? 'Who paid?'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final c = await _pickContact(context, store);
                if (c != null) setState(() => _paidByContact = c);
              },
            ),
          if (_paidBy == SplitPaidBy.me) ...[
            SwitchListTile(
              title: const Text('Also record as an expense'),
              value: _recordExpense,
              onChanged: (v) => setState(() => _recordExpense = v),
            ),
            if (_recordExpense)
              ListTile(
                title: Text(_linkedAccount?.name ?? 'Choose account'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  final a = await showAccountPicker(context, store.activeAccounts);
                  if (a != null) setState(() => _linkedAccount = a);
                },
              ),
          ],
          ListTile(
            title: Text(_category?.name ?? 'Choose category (optional)'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final pick = await showCategoryPicker(context, store, CategoryKind.expense);
              if (pick != null) setState(() => _category = pick.category);
            },
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Participants', style: TextStyle(fontWeight: FontWeight.bold)),
              TextButton(onPressed: _splitEqually, child: const Text('Split equally')),
            ],
          ),
          ..._participants.map((p) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: p.isMe
                          ? const Text('Me')
                          : InkWell(
                              onTap: () async {
                                final c = await _pickContact(context, store);
                                if (c != null) setState(() => p.contact = c);
                              },
                              child: Text(p.contact?.name ?? 'Choose contact'),
                            ),
                    ),
                    Expanded(
                      child: TextField(
                        controller: p.shareCtrl,
                        decoration: const InputDecoration(labelText: 'Share'),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    if (!p.isMe)
                      IconButton(icon: const Icon(Icons.close), onPressed: () => setState(() => _participants.remove(p))),
                  ],
                ),
              )),
          TextButton.icon(
            onPressed: () => setState(() => _participants.add(_ParticipantEntry(isMe: false))),
            icon: const Icon(Icons.add),
            label: const Text('Add participant'),
          ),
        ],
      ),
    );
  }

  Future<Contact?> _pickContact(BuildContext context, AppStore store) {
    return showModalBottomSheet<Contact>(
      context: context,
      builder: (_) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: store.data.contacts.where((c) => !c.archived).map((c) => ListTile(
                title: Text(c.name),
                onTap: () => Navigator.pop(context, c),
              )).toList(),
        ),
      ),
    );
  }
}

class _ParticipantEntry {
  final bool isMe;
  Contact? contact;
  final shareCtrl = TextEditingController();
  _ParticipantEntry({required this.isMe});
}
