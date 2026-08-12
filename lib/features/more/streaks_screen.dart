import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_store.dart';
import '../../widgets/common.dart';

class StreaksScreen extends StatelessWidget {
  const StreaksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final streak = store.data.streak;
    final settings = store.data.settings;

    return Scaffold(
      appBar: AppBar(title: const Text('Streaks & Badges')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CardBox(
            child: Column(
              children: [
                const Icon(Icons.local_fire_department, size: 48, color: Colors.deepOrange),
                const SizedBox(height: 8),
                Text('${streak.currentStreak} days', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                Text(settings.dailySpendingCapForStreak == 0 ? 'No-spend streak' : 'Under-cap streak', style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            title: const Text('Streak tracking enabled'),
            value: settings.streakEnabled,
            onChanged: (v) => store.updateSettings((s) { s.streakEnabled = v; return s; }),
          ),
          ListTile(
            title: const Text('Daily spending cap for streak'),
            subtitle: Text(settings.dailySpendingCapForStreak == 0 ? 'No spending allowed' : settings.dailySpendingCapForStreak.toString()),
            trailing: const Icon(Icons.edit),
            onTap: () async {
              final ctrl = TextEditingController(text: settings.dailySpendingCapForStreak.toString());
              final result = await showDialog<String>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Daily spending cap'),
                  content: TextField(controller: ctrl, keyboardType: TextInputType.number),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                    FilledButton(onPressed: () => Navigator.pop(context, ctrl.text), child: const Text('Save')),
                  ],
                ),
              );
              if (result != null) {
                store.updateSettings((s) { s.dailySpendingCapForStreak = int.tryParse(result) ?? 0; return s; });
              }
            },
          ),
          const SizedBox(height: 20),
          const Text('Badges', style: TextStyle(fontWeight: FontWeight.bold)),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: streak.badges.map((b) {
              final earned = b.earnedAt != null;
              return Column(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: earned ? Colors.amber : Colors.grey.shade300,
                    child: Icon(Icons.military_tech, color: earned ? Colors.white : Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(b.name, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11)),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
