import 'package:flutter/material.dart';

import '../../core/utils/formatters.dart';

class CurrencyConverterScreen extends StatefulWidget {
  const CurrencyConverterScreen({super.key});

  @override
  State<CurrencyConverterScreen> createState() => _CurrencyConverterScreenState();
}

class _CurrencyConverterScreenState extends State<CurrencyConverterScreen> {
  final _amountCtrl = TextEditingController(text: '100');
  String _from = 'USD';
  String _to = 'PHP';

  @override
  Widget build(BuildContext context) {
    final amount = double.tryParse(_amountCtrl.text) ?? 0;
    final result = convertCurrency(amount, _from, _to);
    return Scaffold(
      appBar: AppBar(title: const Text('Currency Exchange')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _amountCtrl,
            decoration: const InputDecoration(labelText: 'Amount'),
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _from,
                decoration: const InputDecoration(labelText: 'From'),
                items: kSupportedCurrencies.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) => setState(() => _from = v ?? _from),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.swap_horiz),
              onPressed: () => setState(() { final t = _from; _from = _to; _to = t; }),
            ),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _to,
                decoration: const InputDecoration(labelText: 'To'),
                items: kSupportedCurrencies.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) => setState(() => _to = v ?? _to),
              ),
            ),
          ]),
          const SizedBox(height: 24),
          Center(child: Text(formatMoney(result, _to), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold))),
          const SizedBox(height: 8),
          const Center(child: Text('Rates are static offline references; connect to Tarsi Cloud for live rates.', style: TextStyle(color: Colors.grey, fontSize: 12), textAlign: TextAlign.center)),
        ],
      ),
    );
  }
}
