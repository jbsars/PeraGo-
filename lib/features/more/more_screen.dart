import 'package:flutter/material.dart';

import '../../core/utils/icon_map.dart';
import '../categories/categories_screen.dart';
import '../categories/tags_screen.dart';
import '../debts/debts_screen.dart';
import '../goals/goals_screen.dart';
import '../installments/installments_screen.dart';
import '../notes/notes_screen.dart';
import '../reports/reports_screen.dart';
import '../settings/backup_screen.dart';
import '../settings/profiles_screen.dart';
import '../settings/settings_screen.dart';
import '../shopping/shopping_screen.dart';
import '../splitting/splitting_screen.dart';
import '../tarsi/tarsi_chat_screen.dart';
import '../tarsi/tarsi_coach_screen.dart';
import '../tools/tools_screen.dart';
import '../trips/trips_screen.dart';
import '../warranty/warranty_screen.dart';
import 'streaks_screen.dart';

class _MoreItem {
  final String label;
  final String icon;
  final WidgetBuilder builder;
  const _MoreItem(this.label, this.icon, this.builder);
}

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  static final _sections = <String, List<_MoreItem>>{
    'Money Management': [
      _MoreItem('Categories', 'category', (_) => const CategoriesScreen()),
      _MoreItem('Tags', 'tag', (_) => const TagsScreen()),
      _MoreItem('Goals', 'goal', (_) => const GoalsScreen()),
      _MoreItem('Debts & Receivables', 'debt', (_) => const DebtsScreen()),
      _MoreItem('Bill Splitting', 'people', (_) => const SplittingScreen()),
      _MoreItem('Installments', 'card', (_) => const InstallmentsScreen()),
      _MoreItem('Travel Mode', 'flight', (_) => const TripsScreen()),
    ],
    'Insights': [
      _MoreItem('Reports & Statistics', 'stock', (_) => const ReportsScreen()),
      _MoreItem('Tarsi Chat', 'chat', (_) => const TarsiChatScreen()),
      _MoreItem('Tarsi Coach', 'coach', (_) => const TarsiCoachScreen()),
      _MoreItem('Streaks & Badges', 'streak', (_) => const StreaksScreen()),
    ],
    'Tools': [
      _MoreItem('Currency, Invoice & Tax Tools', 'calculator', (_) => const ToolsScreen()),
      _MoreItem('Notes', 'note', (_) => const NotesScreen()),
      _MoreItem('Shopping Lists', 'shopping', (_) => const ShoppingScreen()),
      _MoreItem('Warranty Tracker', 'warranty', (_) => const WarrantyScreen()),
    ],
    'Account': [
      _MoreItem('Backup & Export', 'invoice', (_) => const BackupScreen()),
      _MoreItem('Profiles', 'person', (_) => const ProfilesScreen()),
      _MoreItem('Settings', 'other', (_) => const SettingsScreen()),
    ],
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('More')),
      body: ListView(
        children: _sections.entries.map((section) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
                child: Text(section.key, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
              ),
              ...section.value.map((item) => ListTile(
                    leading: Icon(iconFor(item.icon)),
                    title: Text(item.label),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: item.builder)),
                  )),
            ],
          );
        }).toList(),
      ),
    );
  }
}
