import 'package:flutter/material.dart';

Future<double?> showCalculatorPad(BuildContext context, {double initial = 0}) {
  return showModalBottomSheet<double>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (_) => _CalculatorSheet(initial: initial),
  );
}

class _CalculatorSheet extends StatefulWidget {
  final double initial;
  const _CalculatorSheet({required this.initial});

  @override
  State<_CalculatorSheet> createState() => _CalculatorSheetState();
}

class _CalculatorSheetState extends State<_CalculatorSheet> {
  String _expr = '';

  @override
  void initState() {
    super.initState();
    if (widget.initial != 0) {
      _expr = widget.initial % 1 == 0 ? widget.initial.toInt().toString() : widget.initial.toString();
    }
  }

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
    // First pass: × ÷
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

  void _tap(String v) {
    setState(() {
      if (v == '⌫') {
        if (_expr.isNotEmpty) _expr = _expr.substring(0, _expr.length - 1);
      } else if (v == 'C') {
        _expr = '';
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

  @override
  Widget build(BuildContext context) {
    final result = _evaluate(_expr);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Text(_expr.isEmpty ? '0' : _expr, style: const TextStyle(fontSize: 20, color: Colors.grey)),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Text(result.toStringAsFixed(2), style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 16),
            _padGrid(),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(context, result),
                child: const Text('Use amount'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _padGrid() {
    final keys = [
      '7', '8', '9', '÷',
      '4', '5', '6', '×',
      '1', '2', '3', '-',
      '.', '0', '⌫', '+',
    ];
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 1.4,
      children: keys.map((k) {
        final isOp = '÷×-+'.contains(k);
        return Material(
          color: isOp ? Theme.of(context).colorScheme.primaryContainer : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _tap(k),
            child: Center(child: Text(k, style: const TextStyle(fontSize: 20))),
          ),
        );
      }).toList(),
    );
  }
}
