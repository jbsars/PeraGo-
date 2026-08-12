import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/account.dart';
import '../../data/models/category.dart';
import '../../data/models/enums.dart';
import '../../data/models/transaction.dart';
import '../../state/app_store.dart';
import '../../widgets/calculator_pad.dart';
import '../../widgets/pickers.dart';
import 'split_editor_screen.dart';

class AddTransactionScreen extends StatefulWidget {
  final TxType type;
  final Tx? existing;
  const AddTransactionScreen({super.key, required this.type, this.existing});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  late TxType _type;
  double _amount = 0;
  Account? _account;
  Account? _toAccount;
  Category? _category;
  Subcategory? _subcategory;
  DateTime _date = DateTime.now();
  final _noteCtrl = TextEditingController();
  List<String> _tags = [];
  List<String> _images = [];
  List<TxSplit> _splits = [];

  bool _showMore = false;
  String? _foreignCurrency;
  final _foreignAmountCtrl = TextEditingController();
  final _cashbackCtrl = TextEditingController();
  final _grossCtrl = TextEditingController();
  final _withholdingCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _type = widget.type;
    final store = context.read<AppStore>();
    if (widget.existing != null) {
      final t = widget.existing!;
      _amount = t.amount;
      _account = store.accountById(t.accountId);
      _toAccount = store.accountById(t.toAccountId);
      _category = store.categoryById(t.categoryId);
      _subcategory = _category?.subcategories.where((s) => s.id == t.subcategoryId).firstOrNull;
      _date = t.date;
      _noteCtrl.text = t.note ?? '';
      _tags = List.from(t.tags);
      _images = List.from(t.imageUris);
      _splits = List.from(t.splits);
      if (t.cashbackAmount != null) _cashbackCtrl.text = t.cashbackAmount!.toString();
      if (t.grossAmount != null) _grossCtrl.text = t.grossAmount!.toString();
      if (t.withholdingTax != null) _withholdingCtrl.text = t.withholdingTax!.toString();
    } else if (store.activeAccounts.isNotEmpty) {
      _account = store.activeAccounts.first;
    }
  }

  String get _title {
    switch (_type) {
      case TxType.expense:
        return 'Add Expense';
      case TxType.income:
        return 'Add Income';
      case TxType.transfer:
        return 'Add Transfer';
      default:
        return 'Add Transaction';
    }
  }

  Future<void> _pickAmount() async {
    final v = await showCalculatorPad(context, initial: _amount);
    if (v != null) setState(() => _amount = v);
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (d == null) return;
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_date));
    setState(() {
      _date = DateTime(d.year, d.month, d.day, t?.hour ?? _date.hour, t?.minute ?? _date.minute);
    });
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (file != null) setState(() => _images.add(file.path));
  }

  Future<void> _save() async {
    final store = context.read<AppStore>();
    if (_account == null) return;
    if (_amount <= 0 && _splits.isEmpty) return;

    final currency = _account!.currency;
    final tags = _tags;
    final note = _noteCtrl.text.isEmpty ? null : _noteCtrl.text;

    if (widget.existing != null) {
      final t = widget.existing!;
      t.amount = _splits.isNotEmpty ? _splits.fold(0.0, (s, e) => s + e.amount) : _amount;
      t.accountId = _account!.id;
      t.toAccountId = _toAccount?.id;
      t.categoryId = _category?.id;
      t.subcategoryId = _subcategory?.id;
      t.splits = _splits;
      t.date = _date;
      t.note = note;
      t.tags = tags;
      t.imageUris = _images;
      await store.updateTransaction(t);
      if (mounted) Navigator.pop(context);
      return;
    }

    switch (_type) {
      case TxType.expense:
        await store.logExpense(
          accountId: _account!.id,
          amount: _splits.isNotEmpty ? _splits.fold(0.0, (s, e) => s + e.amount) : _amount,
          currency: currency,
          categoryId: _category?.id,
          subcategoryId: _subcategory?.id,
          splits: _splits.isNotEmpty ? _splits : null,
          date: _date,
          note: note,
          tags: tags,
          imageUris: _images,
          originalCurrency: _foreignCurrency,
          originalAmount: double.tryParse(_foreignAmountCtrl.text),
          cashbackAmount: double.tryParse(_cashbackCtrl.text),
        );
        break;
      case TxType.income:
        await store.logIncome(
          accountId: _account!.id,
          amount: _amount,
          currency: currency,
          categoryId: _category?.id,
          subcategoryId: _subcategory?.id,
          date: _date,
          note: note,
          tags: tags,
          imageUris: _images,
          grossAmount: double.tryParse(_grossCtrl.text),
          withholdingTax: double.tryParse(_withholdingCtrl.text),
        );
        break;
      case TxType.transfer:
        if (_toAccount == null) return;
        await store.logTransfer(
          fromAccountId: _account!.id,
          toAccountId: _toAccount!.id,
          amount: _amount,
          currency: currency,
          toAmount: _toAccount!.currency != currency
              ? convertCurrency(_amount, currency, _toAccount!.currency)
              : null,
          date: _date,
          note: note,
          tags: tags,
        );
        break;
      default:
        break;
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final isExpense = _type == TxType.expense;
    final isIncome = _type == TxType.income;
    final isTransfer = _type == TxType.transfer;

    return Scaffold(
      appBar: AppBar(
        title: Text(_title),
        actions: [
          IconButton(onPressed: _save, icon: const Icon(Icons.check)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (widget.existing == null)
            SegmentedButton<TxType>(
              segments: const [
                ButtonSegment(value: TxType.expense, label: Text('Expense')),
                ButtonSegment(value: TxType.income, label: Text('Income')),
                ButtonSegment(value: TxType.transfer, label: Text('Transfer')),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
          const SizedBox(height: 16),
          Center(
            child: GestureDetector(
              onTap: _pickAmount,
              child: Text(
                formatMoney(_splits.isNotEmpty ? _splits.fold(0.0, (s, e) => s + e.amount) : _amount, _account?.currency ?? store.data.settings.baseCurrency),
                style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 24),
          ListTile(
            leading: const Icon(Icons.account_balance_wallet),
            title: Text(_account?.name ?? 'Choose account'),
            subtitle: Text(isTransfer ? 'From account' : 'Account'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final a = await showAccountPicker(context, store.activeAccounts, title: isTransfer ? 'From account' : 'Account');
              if (a != null) setState(() => _account = a);
            },
          ),
          if (isTransfer)
            ListTile(
              leading: const Icon(Icons.account_balance_wallet_outlined),
              title: Text(_toAccount?.name ?? 'Choose destination account'),
              subtitle: const Text('To account'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final a = await showAccountPicker(
                  context,
                  store.activeAccounts.where((a) => a.id != _account?.id).toList(),
                  title: 'To account',
                );
                if (a != null) setState(() => _toAccount = a);
              },
            ),
          if (!isTransfer)
            ListTile(
              leading: const Icon(Icons.category),
              title: Text(_subcategory != null ? '${_category?.name} · ${_subcategory!.name}' : (_category?.name ?? 'Choose category')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final pick = await showCategoryPicker(context, store, isExpense ? CategoryKind.expense : CategoryKind.income);
                if (pick != null) setState(() {
                  _category = pick.category;
                  _subcategory = pick.subcategory;
                });
              },
            ),
          if (isExpense)
            ListTile(
              leading: const Icon(Icons.call_split),
              title: Text(_splits.isEmpty ? 'Split across categories' : '${_splits.length} splits'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final result = await Navigator.of(context).push<List<TxSplit>>(
                  MaterialPageRoute(builder: (_) => SplitEditorScreen(total: _amount, initial: _splits)),
                );
                if (result != null) setState(() => _splits = result);
              },
            ),
          ListTile(
            leading: const Icon(Icons.calendar_today),
            title: Text(formatDateTime(_date)),
            trailing: const Icon(Icons.chevron_right),
            onTap: _pickDate,
          ),
          TextField(
            controller: _noteCtrl,
            decoration: const InputDecoration(labelText: 'Note', prefixIcon: Icon(Icons.notes)),
            maxLines: 2,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              ..._tags.map((id) => Chip(label: Text(store.tagById(id)?.name ?? id))),
              ActionChip(
                avatar: const Icon(Icons.add, size: 16),
                label: const Text('Tags'),
                onPressed: () async {
                  final result = await showTagPicker(context, store, _tags);
                  if (result != null) setState(() => _tags = result);
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              ..._images.map((p) => Chip(avatar: const Icon(Icons.image, size: 16), label: const Text('photo'))),
              ActionChip(
                avatar: const Icon(Icons.add_a_photo, size: 16),
                label: const Text('Attach photo'),
                onPressed: _pickImage,
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => setState(() => _showMore = !_showMore),
            child: Text(_showMore ? 'Hide more options' : 'More options'),
          ),
          if (_showMore) ..._moreOptions(isExpense, isIncome),
        ],
      ),
    );
  }

  List<Widget> _moreOptions(bool isExpense, bool isIncome) {
    return [
      if (isExpense) ...[
        Row(children: [
          Expanded(
            child: DropdownButtonFormField<String>(
              initialValue: _foreignCurrency,
              decoration: const InputDecoration(labelText: 'Foreign currency (optional)'),
              items: kSupportedCurrencies
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _foreignCurrency = v),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _foreignAmountCtrl,
              decoration: const InputDecoration(labelText: 'Original amount'),
              keyboardType: TextInputType.number,
            ),
          ),
        ]),
        const SizedBox(height: 12),
        TextField(
          controller: _cashbackCtrl,
          decoration: const InputDecoration(labelText: 'Cashback amount'),
          keyboardType: TextInputType.number,
        ),
      ],
      if (isIncome) ...[
        TextField(
          controller: _grossCtrl,
          decoration: const InputDecoration(labelText: 'Gross amount (before tax)'),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _withholdingCtrl,
          decoration: const InputDecoration(labelText: 'Withholding tax'),
          keyboardType: TextInputType.number,
        ),
      ],
    ];
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
