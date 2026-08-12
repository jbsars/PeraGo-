import 'dart:convert';
import 'dart:io';

import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/models/app_data.dart';
import '../../state/app_store.dart';
import 'statement_pdf.dart';

class BackupScreen extends StatelessWidget {
  const BackupScreen({super.key});

  Future<void> _exportJson(BuildContext context, AppStore store) async {
    final json = store.exportJson();
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/perago_backup_${DateTime.now().millisecondsSinceEpoch}.json');
    await file.writeAsString(json);
    await SharePlus.instance.share(ShareParams(files: [XFile(file.path)], text: 'PeraGo backup'));
  }

  Future<void> _importJson(BuildContext context, AppStore store) async {
    final result = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: ['json']);
    if (result == null || result.files.single.path == null) return;
    final content = await File(result.files.single.path!).readAsString();
    final data = AppData.fromJson(jsonDecode(content));
    if (!context.mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Restore backup?'),
        content: Text('This will replace your current data with the backup containing ${data.transactions.length} transactions and ${data.accounts.length} accounts.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Restore')),
        ],
      ),
    );
    if (confirmed == true) await store.importBackup(data);
  }

  Future<void> _exportCsv(BuildContext context, AppStore store) async {
    final rows = <List<dynamic>>[
      ['Date', 'Type', 'Amount', 'Currency', 'Account', 'Category', 'Subcategory', 'Note', 'Tags'],
    ];
    for (final t in store.liveTransactions) {
      rows.add([
        t.date.toIso8601String(),
        t.type.name,
        t.amount,
        t.currency,
        store.accountById(t.accountId)?.name ?? '',
        store.categoryById(t.categoryId)?.name ?? '',
        '',
        t.note ?? '',
        t.tags.map((id) => store.tagById(id)?.name ?? '').join('|'),
      ]);
    }
    final csv = Csv().encode(rows);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/perago_transactions_${DateTime.now().millisecondsSinceEpoch}.csv');
    await file.writeAsString(csv);
    await SharePlus.instance.share(ShareParams(files: [XFile(file.path)], text: 'PeraGo transactions CSV'));
  }

  Future<void> _importCsv(BuildContext context, AppStore store) async {
    final result = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: ['csv']);
    if (result == null || result.files.single.path == null) return;
    final content = await File(result.files.single.path!).readAsString();
    final rows = Csv().decode(content);
    if (rows.isEmpty) return;
    var imported = 0;
    for (final row in rows.skip(1)) {
      if (row.length < 4) continue;
      try {
        final date = DateTime.parse(row[0].toString());
        final typeName = row[1].toString();
        final amount = double.tryParse(row[2].toString()) ?? 0;
        final currency = row[3].toString();
        final accountName = row.length > 4 ? row[4].toString() : '';
        final account = store.activeAccounts.where((a) => a.name == accountName).firstOrNull ?? (store.activeAccounts.isNotEmpty ? store.activeAccounts.first : null);
        if (account == null || amount <= 0) continue;
        if (typeName == 'income') {
          await store.logIncome(accountId: account.id, amount: amount, currency: currency, date: date, note: row.length > 7 ? row[7].toString() : null);
        } else {
          await store.logExpense(accountId: account.id, amount: amount, currency: currency, date: date, note: row.length > 7 ? row[7].toString() : null);
        }
        imported++;
      } catch (_) {
        continue;
      }
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Imported $imported transactions')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    return Scaffold(
      appBar: AppBar(title: const Text('Backup & Export')),
      body: ListView(
        children: [
          const Padding(padding: EdgeInsets.fromLTRB(16, 16, 16, 4), child: Text('Full Backup', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey))),
          ListTile(leading: const Icon(Icons.upload_file), title: const Text('Export JSON backup'), onTap: () => _exportJson(context, store)),
          ListTile(leading: const Icon(Icons.download), title: const Text('Restore from JSON backup'), onTap: () => _importJson(context, store)),
          SwitchListTile(
            title: const Text('Automatic daily snapshot'),
            value: store.data.settings.autoBackupEnabled,
            onChanged: (v) => store.updateSettings((s) { s.autoBackupEnabled = v; return s; }),
          ),
          ListTile(leading: const Icon(Icons.history), title: const Text('Browse automatic snapshots'), onTap: () => _showSnapshots(context, store)),
          const Padding(padding: EdgeInsets.fromLTRB(16, 16, 16, 4), child: Text('CSV', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey))),
          ListTile(leading: const Icon(Icons.table_chart), title: const Text('Export CSV'), onTap: () => _exportCsv(context, store)),
          ListTile(leading: const Icon(Icons.table_rows), title: const Text('Import CSV'), onTap: () => _importCsv(context, store)),
          const Padding(padding: EdgeInsets.fromLTRB(16, 16, 16, 4), child: Text('Statements', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey))),
          ListTile(leading: const Icon(Icons.picture_as_pdf), title: const Text('Generate statement PDF'), onTap: () => _generateStatement(context, store)),
        ],
      ),
    );
  }

  Future<void> _showSnapshots(BuildContext context, AppStore store) async {
    final files = await store.listSnapshotFiles();
    if (!context.mounted) return;
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: files.isEmpty
            ? const Padding(padding: EdgeInsets.all(24), child: Text('No snapshots yet'))
            : ListView(
                shrinkWrap: true,
                children: files.map((f) {
                  final name = (f as File).path.split('/').last;
                  return ListTile(
                    title: Text(name),
                    onTap: () async {
                      final data = await store.readSnapshotFile(f);
                      await store.importBackup(data);
                      if (context.mounted) Navigator.pop(context);
                    },
                  );
                }).toList(),
              ),
      ),
    );
  }

  Future<void> _generateStatement(BuildContext context, AppStore store) async {
    final range = await showDateRangePicker(context: context, firstDate: DateTime(2000), lastDate: DateTime(2100));
    if (range == null) return;
    final kind = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Statement type'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(title: const Text('Income only'), onTap: () => Navigator.pop(context, 'income')),
            ListTile(title: const Text('Expense only'), onTap: () => Navigator.pop(context, 'expense')),
            ListTile(title: const Text('Combined'), onTap: () => Navigator.pop(context, 'combined')),
          ],
        ),
      ),
    );
    if (kind == null) return;
    await generateStatementPdf(store, range.start, range.end, kind);
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
