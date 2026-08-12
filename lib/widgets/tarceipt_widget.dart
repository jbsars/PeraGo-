import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

class TarceiptLine {
  final String label;
  final String date;
  final String amount;
  const TarceiptLine(this.label, this.date, this.amount);
}

class TarceiptWidget extends StatelessWidget {
  final String title;
  final String partyName;
  final String totalLabel;
  final String totalAmount;
  final List<TarceiptLine> lines;
  final String remainingLabel;
  final String remainingAmount;

  const TarceiptWidget({
    super.key,
    required this.title,
    required this.partyName,
    required this.totalLabel,
    required this.totalAmount,
    required this.lines,
    required this.remainingLabel,
    required this.remainingAmount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 360,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('PeraGo', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF3D7A6B))),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(fontSize: 14, color: Colors.black54)),
          const Divider(height: 24, color: Colors.black26),
          Text(partyName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.black)),
          const SizedBox(height: 4),
          Text('$totalLabel: $totalAmount', style: const TextStyle(color: Colors.black87)),
          const SizedBox(height: 16),
          ...lines.map((l) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text('${l.date}  ${l.label}', style: const TextStyle(color: Colors.black87, fontSize: 12))),
                    Text(l.amount, style: const TextStyle(color: Colors.black87, fontSize: 12)),
                  ],
                ),
              )),
          const Divider(height: 24, color: Colors.black26),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(remainingLabel, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
              Text(remainingAmount, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black)),
            ],
          ),
        ],
      ),
    );
  }
}

Future<Uint8List?> captureWidgetAsPng(GlobalKey key) async {
  final boundary = key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
  if (boundary == null) return null;
  final image = await boundary.toImage(pixelRatio: 2.5);
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  return byteData?.buffer.asUint8List();
}
