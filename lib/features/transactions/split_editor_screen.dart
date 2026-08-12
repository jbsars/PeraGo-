import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/id.dart';
import '../../data/models/enums.dart';
import '../../data/models/transaction.dart';
import '../../state/app_store.dart';
import '../../widgets/pickers.dart';

class SplitEditorScreen extends StatefulWidget {
  final double total;
  final List<TxSplit> initial;
  const SplitEditorScreen({super.key, required this.total, required this.initial});

  @override
  State<SplitEditorScreen> createState() => _SplitEditorScreenState();
}

class _SplitEditorScreenState extends State<SplitEditorScreen> {
  late List<TxSplit> _splits;

  @override
  void initState() {
    super.initState();
    _splits = widget.initial.isNotEmpty
        ? List.from(widget.initial)
        : [TxSplit(id: newId(), amount: widget.total)];
  }

  double get _sum => _splits.fold(0.0, (s, e) => s + e.amount);

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Split expense'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: () => Navigator.pop(context, _splits),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Total: ${_sum.toStringAsFixed(2)}', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          ..._splits.map((s) => Card(
                child: ListTile(
                  title: Text(store.categoryById(s.categoryId)?.name ?? 'Choose category'),
                  subtitle: TextFormField(
                    initialValue: s.amount.toString(),
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Amount'),
                    onChanged: (v) => setState(() => s.amount = double.tryParse(v) ?? 0),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => setState(() => _splits.remove(s)),
                  ),
                  onTap: () async {
                    final pick = await showCategoryPicker(context, store, CategoryKind.expense);
                    if (pick != null) {
                      setState(() {
                        s.categoryId = pick.category.id;
                        s.subcategoryId = pick.subcategory?.id;
                      });
                    }
                  },
                ),
              )),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => setState(() => _splits.add(TxSplit(id: newId(), amount: 0))),
            icon: const Icon(Icons.add),
            label: const Text('Add split'),
          ),
        ],
      ),
    );
  }
}
