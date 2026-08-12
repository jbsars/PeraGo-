import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/account.dart';
import '../../data/models/category.dart';
import '../../data/models/enums.dart';
import '../../data/models/transaction.dart';
import '../../state/app_store.dart';
import '../../widgets/glass.dart';
import '../../widgets/pickers.dart';
import '../budgets/recurring_form_screen.dart';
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
  String _expr = '';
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

  double get _amount => _evaluate(_expr);

  @override
  void initState() {
    super.initState();
    _type = widget.type;
    final store = context.read<AppStore>();
    if (widget.existing != null) {
      final t = widget.existing!;
      _expr = _trimNum(t.amount);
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

  String _trimNum(double v) => v % 1 == 0 ? v.toInt().toString() : v.toString();

  double _evaluate(String expr) {
    if (expr.isEmpty) return 0;
    final tokens = <String>[];
    var num = '';
    for (final ch in expr.split('')) {
      if ('+-×÷'.contains(ch)) {
        if (num.isNotEmpty) tokens.add(num);
        tokens.add(ch);
        num = '';
      } else {
        num += ch;
      }
    }
    if (num.isNotEmpty) tokens.add(num);
    if (tokens.isEmpty) return 0;
    final pass1 = <String>[];
    var i = 0;
    while (i < tokens.length) {
      if (tokens[i] == '×' || tokens[i] == '÷') {
        final left = double.tryParse(pass1.removeLast()) ?? 0;
        final right = double.tryParse(tokens[++i]) ?? 0;
        pass1.add((tokens[i - 1] == '×' ? left * right : (right == 0 ? 0 : left / right)).toString());
      } else {
        pass1.add(tokens[i]);
      }
      i++;
    }
    double result = double.tryParse(pass1.isNotEmpty ? pass1[0] : '0') ?? 0;
    i = 1;
    while (i < pass1.length - 1) {
      final op = pass1[i];
      final val = double.tryParse(pass1[i + 1]) ?? 0;
      if (op == '+') result += val;
      if (op == '-') result -= val;
      i += 2;
    }
    return result;
  }

  void _tapKey(String v) {
    setState(() {
      if (v == '⌫') {
        if (_expr.isNotEmpty) _expr = _expr.substring(0, _expr.length - 1);
      } else if ('+-×÷'.contains(v)) {
        if (_expr.isEmpty) return;
        final last = _expr[_expr.length - 1];
        if ('+-×÷'.contains(last)) {
          _expr = _expr.substring(0, _expr.length - 1) + v;
        } else {
          _expr += v;
        }
      } else {
        _expr += v;
      }
    });
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime(2000), lastDate: DateTime(2100));
    if (d == null) return;
    if (!mounted) return;
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_date));
    if (!mounted) return;
    setState(() => _date = DateTime(d.year, d.month, d.day, t?.hour ?? _date.hour, t?.minute ?? _date.minute));
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (file != null) setState(() => _images.add(file.path));
  }

  void _openSplit() async {
    final result = await Navigator.of(context).push<List<TxSplit>>(
      MaterialPageRoute(builder: (_) => SplitEditorScreen(total: _amount, initial: _splits)),
    );
    if (result != null) setState(() => _splits = result);
  }

  void _openRepeat() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const RecurringFormScreen()));
  }

  Future<void> _save() async {
    final store = context.read<AppStore>();
    if (_account == null) return;
    final finalAmount = _splits.isNotEmpty ? _splits.fold(0.0, (s, e) => s + e.amount) : _amount;
    if (finalAmount <= 0) return;

    final currency = _account!.currency;
    final tags = _tags;
    final note = _noteCtrl.text.isEmpty ? null : _noteCtrl.text;

    if (widget.existing != null) {
      final t = widget.existing!;
      t.amount = finalAmount;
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
          amount: finalAmount,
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
          amount: finalAmount,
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
          amount: finalAmount,
          currency: currency,
          toAmount: _toAccount!.currency != currency ? convertCurrency(finalAmount, currency, _toAccount!.currency) : null,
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
    final scheme = Theme.of(context).colorScheme;
    final isExpense = _type == TxType.expense;
    final isIncome = _type == TxType.income;
    final isTransfer = _type == TxType.transfer;
    final displayAmount = _splits.isNotEmpty ? _splits.fold(0.0, (s, e) => s + e.amount) : _amount;
    final currency = _account?.currency ?? store.data.settings.baseCurrency;
    final balance = _account != null ? store.accountBalance(_account!.id) : 0.0;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text('PeraGo!', style: TextStyle(fontFamily: 'Lexend', fontWeight: FontWeight.w700, fontSize: 24, color: scheme.primary)),
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.more_vert), onPressed: () => setState(() => _showMore = !_showMore)),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          if (widget.existing == null)
            _typeToggle(context),
          const SizedBox(height: 8),
          Center(
            child: Column(
              children: [
                Text(
                  formatMoney(displayAmount, currency),
                  style: TextStyle(fontFamily: 'Lexend', fontWeight: FontWeight.w700, fontSize: 36, color: scheme.primaryContainer),
                ),
                if (_account != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text('Current balance: ${formatMoney(balance, currency)}', style: Theme.of(context).textTheme.bodySmall),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  if (!isTransfer)
                    Expanded(
                      child: _detailField(
                        context,
                        label: 'Category',
                        value: _subcategory != null ? '${_category?.name} · ${_subcategory!.name}' : (_category?.name ?? 'Choose'),
                        onTap: () async {
                          final pick = await showCategoryPicker(context, store, isExpense ? CategoryKind.expense : CategoryKind.income);
                          if (pick != null) setState(() { _category = pick.category; _subcategory = pick.subcategory; });
                        },
                      ),
                    ),
                  if (!isTransfer) const SizedBox(width: 12),
                  Expanded(
                    child: _detailField(
                      context,
                      label: isTransfer ? 'From account' : 'Account',
                      value: _account?.name ?? 'Choose',
                      onTap: () async {
                        final a = await showAccountPicker(context, store.activeAccounts, title: isTransfer ? 'From account' : 'Account');
                        if (a != null) setState(() => _account = a);
                      },
                    ),
                  ),
                ]),
                if (isTransfer) ...[
                  const SizedBox(height: 12),
                  _detailField(
                    context,
                    label: 'To account',
                    value: _toAccount?.name ?? 'Choose destination',
                    onTap: () async {
                      final a = await showAccountPicker(context, store.activeAccounts.where((a) => a.id != _account?.id).toList(), title: 'To account');
                      if (a != null) setState(() => _toAccount = a);
                    },
                  ),
                ],
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: _detailField(
                      context,
                      label: 'Date',
                      value: formatDateTime(_date),
                      trailingIcon: Icons.calendar_today,
                      onTap: _pickDate,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: scheme.primary.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.photo_camera, color: scheme.primary, size: 18),
                            const SizedBox(width: 8),
                            Text(_images.isEmpty ? 'Receipt' : '${_images.length} photo(s)', style: TextStyle(color: scheme.primary, fontSize: 13)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
                TextField(
                  controller: _noteCtrl,
                  decoration: const InputDecoration(labelText: 'Notes', hintText: 'Add a note or #tag…'),
                ),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 4, children: [
                  ..._tags.map((id) => Chip(label: Text(store.tagById(id)?.name ?? id), visualDensity: VisualDensity.compact)),
                  ActionChip(
                    avatar: const Icon(Icons.add, size: 14),
                    label: const Text('Tags'),
                    visualDensity: VisualDensity.compact,
                    onPressed: () async {
                      final result = await showTagPicker(context, store, _tags);
                      if (result != null) setState(() => _tags = result);
                    },
                  ),
                ]),
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton.icon(onPressed: _openRepeat, icon: const Icon(Icons.autorenew, size: 18), label: const Text('Repeat')),
                      if (isExpense) TextButton.icon(onPressed: _openSplit, icon: const Icon(Icons.call_split, size: 18), label: Text(_splits.isEmpty ? 'Split' : '${_splits.length} splits')),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (_showMore) ...[
            const SizedBox(height: 16),
            GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: _moreOptions(isExpense, isIncome))),
          ],
          const SizedBox(height: 20),
          _keypad(context),
          const SizedBox(height: 16),
          GradientButton(label: 'Save Transaction', icon: Icons.check_circle, expand: true, onPressed: _save),
        ],
      ),
    );
  }

  Widget _typeToggle(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final options = [TxType.expense, TxType.income, TxType.transfer];
    final labels = ['Expense', 'Income', 'Transfer'];
    return GlassCard(
      padding: const EdgeInsets.all(6),
      borderRadius: BorderRadius.circular(14),
      child: Row(
        children: List.generate(options.length, (i) {
          final sel = _type == options[i];
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _type = options[i]),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: sel ? scheme.primaryContainer.withValues(alpha: 0.2) : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  border: sel ? Border.all(color: scheme.primaryContainer.withValues(alpha: 0.4)) : null,
                ),
                alignment: Alignment.center,
                child: Text(labels[i], style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, fontSize: 13, color: sel ? scheme.primaryContainer : scheme.onSurfaceVariant)),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _detailField(BuildContext context, {required String label, required String value, IconData? trailingIcon, required VoidCallback onTap}) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white.withValues(alpha: 0.1))),
            child: Row(children: [
              Expanded(child: Text(value, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurface), overflow: TextOverflow.ellipsis)),
              Icon(trailingIcon ?? Icons.expand_more, size: 18, color: scheme.onSurfaceVariant),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _keypad(BuildContext context) {
    final keys = ['7', '8', '9', '4', '5', '6', '1', '2', '3', '.', '0', '⌫'];
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 1.8,
      children: keys.map((k) {
        return GlassCard(
          padding: EdgeInsets.zero,
          borderRadius: BorderRadius.circular(12),
          onTap: () => _tapKey(k),
          child: Center(
            child: k == '⌫'
                ? const Icon(Icons.backspace_outlined)
                : Text(k, style: const TextStyle(fontFamily: 'Lexend', fontSize: 20, fontWeight: FontWeight.w600)),
          ),
        );
      }).toList(),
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
              items: kSupportedCurrencies.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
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
        TextField(controller: _cashbackCtrl, decoration: const InputDecoration(labelText: 'Cashback amount'), keyboardType: TextInputType.number),
      ],
      if (isIncome) ...[
        TextField(controller: _grossCtrl, decoration: const InputDecoration(labelText: 'Gross amount (before tax)'), keyboardType: TextInputType.number),
        const SizedBox(height: 12),
        TextField(controller: _withholdingCtrl, decoration: const InputDecoration(labelText: 'Withholding tax'), keyboardType: TextInputType.number),
      ],
    ];
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
