import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/enums.dart';
import '../../state/app_store.dart';

Future<void> generateStatementPdf(AppStore store, DateTime start, DateTime end, String kind) async {
  var txs = store.transactionsInRange(start, end);
  if (kind == 'income') {
    txs = txs.where((t) => t.type == TxType.income).toList();
  } else if (kind == 'expense') {
    txs = txs.where((t) => t.type == TxType.expense).toList();
  } else {
    txs = txs.where((t) => t.type == TxType.income || t.type == TxType.expense).toList();
  }
  txs.sort((a, b) => a.date.compareTo(b.date));

  final totalIncome = txs.where((t) => t.type == TxType.income).fold(0.0, (s, t) => s + t.amount);
  final totalExpense = txs.where((t) => t.type == TxType.expense).fold(0.0, (s, t) => s + t.amount);
  final cur = store.data.settings.baseCurrency;

  final doc = pw.Document();
  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    build: (context) => [
      pw.Text('PeraGo Statement', style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
      pw.Text('${formatDate(start)} - ${formatDate(end)}'),
      pw.SizedBox(height: 16),
      pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
        pw.Text('Total income: ${formatMoney(totalIncome, cur)}'),
        pw.Text('Total expense: ${formatMoney(totalExpense, cur)}'),
        pw.Text('Net: ${formatMoney(totalIncome - totalExpense, cur)}'),
      ]),
      pw.SizedBox(height: 16),
      pw.Table(
        border: pw.TableBorder.all(color: PdfColors.grey400),
        columnWidths: const {0: pw.FlexColumnWidth(1.2), 1: pw.FlexColumnWidth(1), 2: pw.FlexColumnWidth(1.5), 3: pw.FlexColumnWidth(1)},
        children: [
          pw.TableRow(decoration: const pw.BoxDecoration(color: PdfColors.grey200), children: [
            _cell('Date', bold: true),
            _cell('Type', bold: true),
            _cell('Category', bold: true),
            _cell('Amount', bold: true),
          ]),
          ...txs.map((t) => pw.TableRow(children: [
                _cell(formatDate(t.date)),
                _cell(t.type.name),
                _cell(store.categoryById(t.categoryId)?.name ?? ''),
                _cell(formatMoney(t.amount, t.currency)),
              ])),
        ],
      ),
    ],
  ));
  await Printing.sharePdf(bytes: await doc.save(), filename: 'perago_statement.pdf');
}

pw.Widget _cell(String text, {bool bold = false}) => pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(text, style: pw.TextStyle(fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal, fontSize: 9)),
    );
