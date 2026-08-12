import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../core/utils/id.dart';
import '../../data/models/profile_settings.dart';
import '../../state/app_store.dart';

class InvoiceLine {
  final id = newId();
  final descCtrl = TextEditingController();
  final qtyCtrl = TextEditingController(text: '1');
  final rateCtrl = TextEditingController(text: '0');

  double get total => (double.tryParse(qtyCtrl.text) ?? 0) * (double.tryParse(rateCtrl.text) ?? 0);
}

class InvoiceGeneratorScreen extends StatefulWidget {
  const InvoiceGeneratorScreen({super.key});

  @override
  State<InvoiceGeneratorScreen> createState() => _InvoiceGeneratorScreenState();
}

class _InvoiceGeneratorScreenState extends State<InvoiceGeneratorScreen> {
  final _invoiceNoCtrl = TextEditingController(text: 'INV-0001');
  final _clientNameCtrl = TextEditingController();
  final _clientEmailCtrl = TextEditingController();
  final _termsCtrl = TextEditingController();
  DateTime _issueDate = DateTime.now();
  DateTime _dueDate = DateTime.now().add(const Duration(days: 15));
  String _currency = 'PHP';
  final List<InvoiceLine> _lines = [InvoiceLine()];

  late BusinessInfo _biz;
  final _bizNameCtrl = TextEditingController();
  final _ownerCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _taxIdCtrl = TextEditingController();
  final _websiteCtrl = TextEditingController();
  final _paymentDetailsCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _biz = context.read<AppStore>().data.businessInfo;
    _bizNameCtrl.text = _biz.businessName;
    _ownerCtrl.text = _biz.ownerName;
    _contactCtrl.text = _biz.contactDetails ?? '';
    _addressCtrl.text = _biz.address ?? '';
    _taxIdCtrl.text = _biz.taxId ?? '';
    _websiteCtrl.text = _biz.website ?? '';
    _paymentDetailsCtrl.text = _biz.paymentDetails ?? '';
    _currency = context.read<AppStore>().data.settings.baseCurrency;
  }

  double get _total => _lines.fold(0.0, (s, l) => s + l.total);

  void _saveBusinessInfo() {
    final store = context.read<AppStore>();
    _biz.businessName = _bizNameCtrl.text;
    _biz.ownerName = _ownerCtrl.text;
    _biz.contactDetails = _contactCtrl.text;
    _biz.address = _addressCtrl.text;
    _biz.taxId = _taxIdCtrl.text;
    _biz.website = _websiteCtrl.text;
    _biz.paymentDetails = _paymentDetailsCtrl.text;
    store.updateSettings((s) => s);
  }

  Future<void> _generatePdf() async {
    _saveBusinessInfo();
    final doc = pw.Document();
    doc.addPage(pw.Page(
      pageFormat: PdfPageFormat.a4,
      build: (context) => pw.Padding(
        padding: const pw.EdgeInsets.all(32),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(_bizNameCtrl.text.isEmpty ? 'Your Business' : _bizNameCtrl.text, style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
            if (_ownerCtrl.text.isNotEmpty) pw.Text(_ownerCtrl.text),
            if (_addressCtrl.text.isNotEmpty) pw.Text(_addressCtrl.text),
            if (_contactCtrl.text.isNotEmpty) pw.Text(_contactCtrl.text),
            if (_taxIdCtrl.text.isNotEmpty) pw.Text('Tax ID: ${_taxIdCtrl.text}'),
            pw.SizedBox(height: 20),
            pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
              pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                pw.Text('Bill To:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.Text(_clientNameCtrl.text),
                pw.Text(_clientEmailCtrl.text),
              ]),
              pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
                pw.Text('Invoice #: ${_invoiceNoCtrl.text}'),
                pw.Text('Issue date: ${formatDate(_issueDate)}'),
                pw.Text('Due date: ${formatDate(_dueDate)}'),
              ]),
            ]),
            pw.SizedBox(height: 20),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey400),
              columnWidths: const {0: pw.FlexColumnWidth(3), 1: pw.FlexColumnWidth(1), 2: pw.FlexColumnWidth(1), 3: pw.FlexColumnWidth(1)},
              children: [
                pw.TableRow(decoration: const pw.BoxDecoration(color: PdfColors.grey200), children: [
                  _cell('Description', bold: true),
                  _cell('Qty', bold: true),
                  _cell('Rate', bold: true),
                  _cell('Total', bold: true),
                ]),
                ..._lines.map((l) => pw.TableRow(children: [
                      _cell(l.descCtrl.text),
                      _cell(l.qtyCtrl.text),
                      _cell(l.rateCtrl.text),
                      _cell(l.total.toStringAsFixed(2)),
                    ])),
              ],
            ),
            pw.SizedBox(height: 12),
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Text('Total: ${formatMoney(_total, _currency)}', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
            ),
            pw.SizedBox(height: 20),
            if (_paymentDetailsCtrl.text.isNotEmpty) ...[
              pw.Text('Payment details', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text(_paymentDetailsCtrl.text),
              pw.SizedBox(height: 8),
            ],
            if (_termsCtrl.text.isNotEmpty) ...[
              pw.Text('Notes / Terms', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text(_termsCtrl.text),
            ],
          ],
        ),
      ),
    ));
    await Printing.sharePdf(bytes: await doc.save(), filename: '${_invoiceNoCtrl.text}.pdf');
  }

  pw.Widget _cell(String text, {bool bold = false}) => pw.Padding(
        padding: const pw.EdgeInsets.all(6),
        child: pw.Text(text, style: pw.TextStyle(fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal, fontSize: 10)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Invoice Generator'),
        actions: [IconButton(icon: const Icon(Icons.picture_as_pdf), onPressed: _generatePdf)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Your business', style: TextStyle(fontWeight: FontWeight.bold)),
          TextField(controller: _bizNameCtrl, decoration: const InputDecoration(labelText: 'Business name')),
          TextField(controller: _ownerCtrl, decoration: const InputDecoration(labelText: 'Owner')),
          TextField(controller: _contactCtrl, decoration: const InputDecoration(labelText: 'Contact details')),
          TextField(controller: _addressCtrl, decoration: const InputDecoration(labelText: 'Address')),
          TextField(controller: _taxIdCtrl, decoration: const InputDecoration(labelText: 'Tax ID')),
          TextField(controller: _websiteCtrl, decoration: const InputDecoration(labelText: 'Website')),
          TextField(controller: _paymentDetailsCtrl, decoration: const InputDecoration(labelText: 'Payment details / bank info'), maxLines: 2),
          const SizedBox(height: 20),
          const Text('Invoice', style: TextStyle(fontWeight: FontWeight.bold)),
          TextField(controller: _invoiceNoCtrl, decoration: const InputDecoration(labelText: 'Invoice number')),
          TextField(controller: _clientNameCtrl, decoration: const InputDecoration(labelText: 'Client name')),
          TextField(controller: _clientEmailCtrl, decoration: const InputDecoration(labelText: 'Client email')),
          DropdownButtonFormField<String>(
            initialValue: _currency,
            decoration: const InputDecoration(labelText: 'Currency'),
            items: kSupportedCurrencies.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: (v) => setState(() => _currency = v ?? _currency),
          ),
          ListTile(
            title: Text('Issue date: ${formatDate(_issueDate)}'),
            onTap: () async {
              final d = await showDatePicker(context: context, initialDate: _issueDate, firstDate: DateTime(2000), lastDate: DateTime(2100));
              if (d != null) setState(() => _issueDate = d);
            },
          ),
          ListTile(
            title: Text('Due date: ${formatDate(_dueDate)}'),
            onTap: () async {
              final d = await showDatePicker(context: context, initialDate: _dueDate, firstDate: DateTime(2000), lastDate: DateTime(2100));
              if (d != null) setState(() => _dueDate = d);
            },
          ),
          const SizedBox(height: 12),
          const Text('Line items', style: TextStyle(fontWeight: FontWeight.bold)),
          ..._lines.map((l) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(children: [
                  TextField(controller: l.descCtrl, decoration: const InputDecoration(labelText: 'Description'), onChanged: (_) => setState(() {})),
                  Row(children: [
                    Expanded(child: TextField(controller: l.qtyCtrl, decoration: const InputDecoration(labelText: 'Qty'), keyboardType: TextInputType.number, onChanged: (_) => setState(() {}))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: l.rateCtrl, decoration: const InputDecoration(labelText: 'Rate'), keyboardType: TextInputType.number, onChanged: (_) => setState(() {}))),
                    IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => setState(() => _lines.remove(l))),
                  ]),
                  const Divider(),
                ]),
              )),
          TextButton.icon(onPressed: () => setState(() => _lines.add(InvoiceLine())), icon: const Icon(Icons.add), label: const Text('Add line item')),
          const SizedBox(height: 8),
          Text('Total: ${formatMoney(_total, _currency)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          TextField(controller: _termsCtrl, decoration: const InputDecoration(labelText: 'Notes / payment terms'), maxLines: 3),
        ],
      ),
    );
  }
}
