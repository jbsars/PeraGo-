import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../core/utils/id.dart';
import '../../data/models/tag.dart';
import '../../state/app_store.dart';
import '../../widgets/common.dart';
import '../categories/tag_detail_screen.dart';

class TripsScreen extends StatelessWidget {
  const TripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final activeTrip = store.data.trips.where((t) => t.active).firstOrNull;
    final pastTrips = store.data.trips.where((t) => !t.active).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Travel Mode')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (activeTrip == null)
            CardBox(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('No active trip', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('Start a trip to automatically tag your local spending.', style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 12),
                  FilledButton(onPressed: () => _startTrip(context, store), child: const Text('Start Trip')),
                ],
              ),
            )
          else
            CardBox(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(activeTrip.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  Text('Started ${formatDate(activeTrip.startDate)}', style: const TextStyle(color: Colors.grey)),
                  const SizedBox(height: 12),
                  Row(children: [
                    OutlinedButton(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TagDetailScreen(tagId: activeTrip.tagId))),
                      child: const Text('View spending'),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(onPressed: () => store.endTrip(activeTrip.id), child: const Text('End Trip')),
                  ]),
                ],
              ),
            ),
          const SizedBox(height: 24),
          if (pastTrips.isNotEmpty) ...[
            const Text('Past trips', style: TextStyle(fontWeight: FontWeight.bold)),
            ...pastTrips.map((t) => ListTile(
                  title: Text(t.name),
                  subtitle: Text('${formatDate(t.startDate)} - ${t.endDate != null ? formatDate(t.endDate!) : ''}'),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TagDetailScreen(tagId: t.tagId))),
                )),
          ],
        ],
      ),
    );
  }

  Future<void> _startTrip(BuildContext context, AppStore store) async {
    final ctrl = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Trip name'),
        content: TextField(controller: ctrl, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, ctrl.text.trim()), child: const Text('Start')),
        ],
      ),
    );
    if (name == null || name.isEmpty) return;
    final tag = Tag(id: newId(), name: 'Trip: $name');
    await store.upsertTag(tag);
    await store.upsertTrip(Trip(id: newId(), name: name, startDate: DateTime.now(), tagId: tag.id));
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
