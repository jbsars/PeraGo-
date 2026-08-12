import 'package:flutter/material.dart';

import '../../widgets/common.dart';

/// Tarsi Cloud is an optional paid subscription layer (sync, Shared
/// Groups, Cloud bill splitting, Cloud AI) that requires a hosted
/// backend and account system. This build has no backend configured,
/// so these screens present the feature set and leave sign-in disabled
/// rather than faking a connection.
class TarsiCloudScreen extends StatelessWidget {
  const TarsiCloudScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tarsi Cloud')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Tarsi Cloud is not connected', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text(
                  'PeraGo works fully offline without Tarsi Cloud. This build does not include a cloud backend, so sign-in, sync, Shared Groups, Cloud bill splitting, and Cloud AI are shown below for reference but are not active.',
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Tarsi Cloud sign-in requires a configured backend')),
                  ),
                  child: const Text('Sign in with Google or Apple'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const _FeatureSection(title: 'Profile Sync', items: [
            'Sync your active profile across devices',
            'Automatic sync on app open or data change',
            'Manual push / pull',
            'Conflict detection with direction choice',
          ]),
          const _FeatureSection(title: 'Shared Groups', items: [
            'Collaborative spaces for partners, families, roommates',
            'Shared accounts, expenses, and income',
            'Invite members by email',
          ]),
          const _FeatureSection(title: 'Cloud Bill Splitting', items: [
            'Invite participants by email',
            'Track settled and unsettled shares',
            'Invited users can settle without a subscription',
          ]),
          const _FeatureSection(title: 'Cloud AI', items: [
            'More flexible questions about your financial data',
            'Server-side AI responses with daily usage allowance',
          ]),
        ],
      ),
    );
  }
}

class _FeatureSection extends StatelessWidget {
  final String title;
  final List<String> items;
  const _FeatureSection({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          ...items.map((i) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(children: [
                  const Icon(Icons.lock_outline, size: 14, color: Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(child: Text(i, style: const TextStyle(color: Colors.grey))),
                ]),
              )),
        ],
      ),
    );
  }
}
