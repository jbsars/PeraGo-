import 'package:flutter/material.dart';

import '../../core/utils/formatters.dart';
import '../../widgets/common.dart';
import 'ph_tax_calculator.dart';

class PhTaxCalculatorScreen extends StatefulWidget {
  const PhTaxCalculatorScreen({super.key});

  @override
  State<PhTaxCalculatorScreen> createState() => _PhTaxCalculatorScreenState();
}

class _PhTaxCalculatorScreenState extends State<PhTaxCalculatorScreen> {
  bool _isCompensation = true;
  final _amountCtrl = TextEditingController(text: '30000');

  @override
  Widget build(BuildContext context) {
    final monthly = double.tryParse(_amountCtrl.text) ?? 0;

    double sss = 0, philhealth = 0, pagibig = 0, taxableMonthly = monthly, monthlyTax = 0;
    if (_isCompensation) {
      sss = estimateMonthlySss(monthly);
      philhealth = estimateMonthlyPhilHealth(monthly);
      pagibig = estimateMonthlyPagIbig(monthly);
      taxableMonthly = (monthly - sss - philhealth - pagibig).clamp(0, double.infinity);
    }
    final annualTaxable = taxableMonthly * 12;
    final annualTax = computeAnnualIncomeTax(annualTaxable);
    monthlyTax = annualTax / 12;
    final takeHome = monthly - sss - philhealth - pagibig - monthlyTax;

    return Scaffold(
      appBar: AppBar(title: const Text('Philippine Tax Calculator')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: true, label: Text('Compensation (gross)')),
              ButtonSegment(value: false, label: Text('Taxable net income')),
            ],
            selected: {_isCompensation},
            onSelectionChanged: (s) => setState(() => _isCompensation = s.first),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _amountCtrl,
            decoration: InputDecoration(labelText: _isCompensation ? 'Monthly gross compensation' : 'Monthly taxable net income'),
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 20),
          if (_isCompensation) ...[
            CardBox(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Estimated statutory deductions', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  _row('SSS', sss),
                  _row('PhilHealth', philhealth),
                  _row('Pag-IBIG', pagibig),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          CardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Income tax', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                _row('Taxable income (monthly)', taxableMonthly),
                _row('Taxable income (annual)', annualTaxable),
                _row('Estimated annual tax', annualTax),
                _row('Estimated monthly tax', monthlyTax),
              ],
            ),
          ),
          const SizedBox(height: 12),
          CardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Estimated take-home pay', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(formatMoney(takeHome, 'PHP'), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Uses the BIR graduated tax schedule under the TRAIN law (RA 10963), effective 2023 onward. SSS, PhilHealth, and Pag-IBIG figures are simplified estimates using floor/ceiling contribution rates and may differ from the official contribution tables. Verify with BIR/SSS/PhilHealth/Pag-IBIG for exact figures.',
            style: TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, double value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [Text(label), Text(formatMoney(value, 'PHP'))],
        ),
      );
}
