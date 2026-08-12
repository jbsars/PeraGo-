import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/icon_map.dart';
import '../../core/utils/id.dart';
import '../../data/models/account.dart';
import '../../data/models/enums.dart';
import '../../state/app_store.dart';

const _kindLabels = {
  AccountKind.cash: 'Cash',
  AccountKind.debit: 'Debit card',
  AccountKind.bank: 'Bank account',
  AccountKind.ewallet: 'E-wallet',
  AccountKind.creditCard: 'Credit card',
  AccountKind.loan: 'Loan',
  AccountKind.asset: 'Asset',
  AccountKind.usStock: 'U.S. stock',
  AccountKind.phStock: 'Philippine stock',
  AccountKind.crypto: 'Crypto',
};

const _kindIcons = {
  AccountKind.cash: 'cash',
  AccountKind.debit: 'card',
  AccountKind.bank: 'bank',
  AccountKind.ewallet: 'ewallet',
  AccountKind.creditCard: 'card',
  AccountKind.loan: 'loan',
  AccountKind.asset: 'asset',
  AccountKind.usStock: 'stock',
  AccountKind.phStock: 'stock',
  AccountKind.crypto: 'crypto',
};

class AccountFormScreen extends StatefulWidget {
  final Account? existing;
  const AccountFormScreen({super.key, this.existing});

  @override
  State<AccountFormScreen> createState() => _AccountFormScreenState();
}

class _AccountFormScreenState extends State<AccountFormScreen> {
  AccountKind _kind = AccountKind.cash;
  final _nameCtrl = TextEditingController();
  final _openingCtrl = TextEditingController(text: '0');
  final _groupCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _currency = 'PHP';
  String _icon = 'cash';
  String _color = '#4F8EF7';
  bool _includeInNetBalance = true;

  final _creditLimitCtrl = TextEditingController();
  int _statementDay = 15;
  int _dueDay = 5;
  bool _showUsedCredit = true;
  bool _includeCcInNetWorth = true;

  final _principalCtrl = TextEditingController();
  final _loanRateCtrl = TextEditingController();
  InterestType _interestType = InterestType.flat;
  final _loanPaymentCtrl = TextEditingController();
  final _loanTermCtrl = TextEditingController();
  bool _loanCountsAsExpense = true;

  final _assetValueCtrl = TextEditingController();
  final _appreciationCtrl = TextEditingController();

  final _symbolCtrl = TextEditingController();
  final _unitsCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();

  final _maintainingCtrl = TextEditingController();
  final _interestRateCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final a = widget.existing;
    if (a != null) {
      _kind = a.kind;
      _nameCtrl.text = a.name;
      _openingCtrl.text = a.openingBalance.toString();
      _groupCtrl.text = a.group ?? '';
      _notesCtrl.text = a.notes ?? '';
      _currency = a.currency;
      _icon = a.icon;
      _color = a.color;
      _includeInNetBalance = a.includeInNetBalance;
      _creditLimitCtrl.text = (a.creditLimit ?? 0).toString();
      _statementDay = a.statementDay ?? 15;
      _dueDay = a.paymentDueDay ?? 5;
      _showUsedCredit = a.showUsedCreditInWallet;
      _includeCcInNetWorth = a.includeCreditDebtInNetWorth;
      _principalCtrl.text = (a.principal ?? 0).toString();
      _loanRateCtrl.text = (a.loanInterestRate ?? 0).toString();
      _interestType = a.loanInterestType ?? InterestType.flat;
      _loanPaymentCtrl.text = (a.loanPaymentAmount ?? 0).toString();
      _loanTermCtrl.text = (a.loanTermMonths ?? 0).toString();
      _loanCountsAsExpense = a.loanPaymentsCountAsExpense;
      _assetValueCtrl.text = (a.assetValue ?? 0).toString();
      _appreciationCtrl.text = (a.annualAppreciationRate ?? 0).toString();
      _symbolCtrl.text = a.symbol ?? '';
      _unitsCtrl.text = (a.units ?? 0).toString();
      _priceCtrl.text = (a.lastPrice ?? 0).toString();
      _maintainingCtrl.text = (a.maintainingBalance ?? 0).toString();
      _interestRateCtrl.text = (a.interestRate ?? 0).toString();
    }
  }

  void _save() {
    final store = context.read<AppStore>();
    final account = widget.existing ?? Account(id: newId(), name: '', kind: _kind, currency: _currency);
    account.name = _nameCtrl.text.trim().isEmpty ? _kindLabels[_kind]! : _nameCtrl.text.trim();
    account.kind = _kind;
    account.currency = _currency;
    account.openingBalance = double.tryParse(_openingCtrl.text) ?? 0;
    account.group = _groupCtrl.text.isEmpty ? null : _groupCtrl.text;
    account.notes = _notesCtrl.text.isEmpty ? null : _notesCtrl.text;
    account.icon = _icon;
    account.color = _color;
    account.includeInNetBalance = _includeInNetBalance;

    if (_kind == AccountKind.creditCard) {
      account.creditLimit = double.tryParse(_creditLimitCtrl.text);
      account.statementDay = _statementDay;
      account.paymentDueDay = _dueDay;
      account.showUsedCreditInWallet = _showUsedCredit;
      account.includeCreditDebtInNetWorth = _includeCcInNetWorth;
    }
    if (_kind == AccountKind.loan) {
      account.principal = double.tryParse(_principalCtrl.text);
      account.loanInterestRate = double.tryParse(_loanRateCtrl.text);
      account.loanInterestType = _interestType;
      account.loanPaymentAmount = double.tryParse(_loanPaymentCtrl.text);
      account.loanTermMonths = int.tryParse(_loanTermCtrl.text);
      account.loanStartDate ??= DateTime.now();
      account.loanPaymentsCountAsExpense = _loanCountsAsExpense;
      account.openingBalance = account.principal ?? 0;
    }
    if (_kind == AccountKind.asset) {
      account.assetValue = double.tryParse(_assetValueCtrl.text);
      account.annualAppreciationRate = double.tryParse(_appreciationCtrl.text);
    }
    if (_kind == AccountKind.usStock || _kind == AccountKind.phStock || _kind == AccountKind.crypto) {
      account.symbol = _symbolCtrl.text.toUpperCase();
      account.units = double.tryParse(_unitsCtrl.text);
      account.lastPrice = double.tryParse(_priceCtrl.text);
      account.priceUpdatedAt = DateTime.now();
    }
    if (_kind == AccountKind.debit || _kind == AccountKind.bank) {
      account.maintainingBalance = double.tryParse(_maintainingCtrl.text);
      account.interestRate = double.tryParse(_interestRateCtrl.text);
    }

    store.upsertAccount(account);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Add Account' : 'Edit Account'),
        actions: [IconButton(icon: const Icon(Icons.check), onPressed: _save)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (widget.existing == null) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AccountKind.values.map((k) {
                final selected = _kind == k;
                return ChoiceChip(
                  label: Text(_kindLabels[k]!),
                  selected: selected,
                  onSelected: (_) => setState(() {
                    _kind = k;
                    _icon = _kindIcons[k]!;
                  }),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
          ],
          TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Account name')),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _currency,
            decoration: const InputDecoration(labelText: 'Currency'),
            items: kSupportedCurrencies.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: (v) => setState(() => _currency = v ?? _currency),
          ),
          const SizedBox(height: 12),
          if (_kind != AccountKind.loan)
            TextField(
              controller: _openingCtrl,
              decoration: const InputDecoration(labelText: 'Opening balance'),
              keyboardType: TextInputType.number,
            ),
          const SizedBox(height: 12),
          TextField(controller: _groupCtrl, decoration: const InputDecoration(labelText: 'Account group (optional)')),
          const SizedBox(height: 12),
          SwitchListTile(
            title: const Text('Include in net balance'),
            value: _includeInNetBalance,
            onChanged: (v) => setState(() => _includeInNetBalance = v),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: kIconMap.keys.take(24).map((name) {
              return GestureDetector(
                onTap: () => setState(() => _icon = name),
                child: CircleAvatar(
                  backgroundColor: _icon == name ? colorFromHex(_color) : Colors.grey.shade300,
                  child: Icon(iconFor(name), color: _icon == name ? Colors.white : Colors.black54, size: 18),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          ..._typeSpecificFields(),
          const SizedBox(height: 12),
          TextField(controller: _notesCtrl, decoration: const InputDecoration(labelText: 'Notes'), maxLines: 3),
        ],
      ),
    );
  }

  List<Widget> _typeSpecificFields() {
    switch (_kind) {
      case AccountKind.creditCard:
        return [
          TextField(controller: _creditLimitCtrl, decoration: const InputDecoration(labelText: 'Credit limit'), keyboardType: TextInputType.number),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _daySelector('Statement day', _statementDay, (v) => setState(() => _statementDay = v))),
            const SizedBox(width: 12),
            Expanded(child: _daySelector('Payment due day', _dueDay, (v) => setState(() => _dueDay = v))),
          ]),
          SwitchListTile(
            title: const Text('Show used credit in Wallet'),
            subtitle: const Text('Off shows available credit instead'),
            value: _showUsedCredit,
            onChanged: (v) => setState(() => _showUsedCredit = v),
          ),
          SwitchListTile(
            title: const Text('Include debt in net worth'),
            value: _includeCcInNetWorth,
            onChanged: (v) => setState(() => _includeCcInNetWorth = v),
          ),
        ];
      case AccountKind.loan:
        return [
          TextField(controller: _principalCtrl, decoration: const InputDecoration(labelText: 'Principal amount'), keyboardType: TextInputType.number),
          const SizedBox(height: 12),
          TextField(controller: _loanRateCtrl, decoration: const InputDecoration(labelText: 'Interest rate (%)'), keyboardType: TextInputType.number),
          const SizedBox(height: 12),
          SegmentedButton<InterestType>(
            segments: const [
              ButtonSegment(value: InterestType.flat, label: Text('Flat')),
              ButtonSegment(value: InterestType.reducingBalance, label: Text('Reducing balance')),
            ],
            selected: {_interestType},
            onSelectionChanged: (s) => setState(() => _interestType = s.first),
          ),
          const SizedBox(height: 12),
          TextField(controller: _loanPaymentCtrl, decoration: const InputDecoration(labelText: 'Payment amount per period'), keyboardType: TextInputType.number),
          const SizedBox(height: 12),
          TextField(controller: _loanTermCtrl, decoration: const InputDecoration(labelText: 'Term (months)'), keyboardType: TextInputType.number),
          SwitchListTile(
            title: const Text('Payments count as expenses'),
            value: _loanCountsAsExpense,
            onChanged: (v) => setState(() => _loanCountsAsExpense = v),
          ),
        ];
      case AccountKind.asset:
        return [
          TextField(controller: _assetValueCtrl, decoration: const InputDecoration(labelText: 'Current value'), keyboardType: TextInputType.number),
          const SizedBox(height: 12),
          TextField(controller: _appreciationCtrl, decoration: const InputDecoration(labelText: 'Annual appreciation rate (%)'), keyboardType: TextInputType.number),
        ];
      case AccountKind.usStock:
      case AccountKind.phStock:
      case AccountKind.crypto:
        return [
          TextField(controller: _symbolCtrl, decoration: const InputDecoration(labelText: 'Symbol (e.g. AAPL, BTC)')),
          const SizedBox(height: 12),
          TextField(controller: _unitsCtrl, decoration: const InputDecoration(labelText: 'Units held'), keyboardType: TextInputType.number),
          const SizedBox(height: 12),
          TextField(controller: _priceCtrl, decoration: const InputDecoration(labelText: 'Price per unit'), keyboardType: TextInputType.number),
        ];
      case AccountKind.debit:
      case AccountKind.bank:
        return [
          TextField(controller: _maintainingCtrl, decoration: const InputDecoration(labelText: 'Maintaining balance'), keyboardType: TextInputType.number),
          const SizedBox(height: 12),
          TextField(controller: _interestRateCtrl, decoration: const InputDecoration(labelText: 'Interest rate (%)'), keyboardType: TextInputType.number),
        ];
      default:
        return [];
    }
  }

  Widget _daySelector(String label, int value, ValueChanged<int> onChanged) {
    return DropdownButtonFormField<int>(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: List.generate(31, (i) => i + 1).map((d) => DropdownMenuItem(value: d, child: Text('$d'))).toList(),
      onChanged: (v) => onChanged(v ?? value),
    );
  }
}
