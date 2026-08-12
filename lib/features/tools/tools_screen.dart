import 'package:flutter/material.dart';

import 'currency_converter_screen.dart';
import 'invoice_generator_screen.dart';
import 'ph_tax_calculator_screen.dart';

class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Money Tools')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.currency_exchange),
            title: const Text('Currency Exchange'),
            subtitle: const Text('Convert between 40+ currencies'),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CurrencyConverterScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.description),
            title: const Text('Invoice Generator'),
            subtitle: const Text('Create and export a polished invoice PDF'),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const InvoiceGeneratorScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.calculate),
            title: const Text('Philippine Tax Calculator'),
            subtitle: const Text('Estimate income tax and statutory deductions'),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PhTaxCalculatorScreen())),
          ),
        ],
      ),
    );
  }
}
