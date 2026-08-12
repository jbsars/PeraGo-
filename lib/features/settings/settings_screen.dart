import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/enums.dart';
import '../../state/app_store.dart';
import '../tarsi_cloud/tarsi_cloud_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final s = store.data.settings;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const Padding(padding: EdgeInsets.fromLTRB(16, 16, 16, 4), child: Text('Appearance', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey))),
          ListTile(
            title: const Text('Theme'),
            trailing: DropdownButton<AppearanceMode>(
              value: s.appearance,
              items: AppearanceMode.values.map((m) => DropdownMenuItem(value: m, child: Text(m.name))).toList(),
              onChanged: (v) => store.updateSettings((s) { s.appearance = v ?? s.appearance; return s; }),
            ),
          ),
          SwitchListTile(
            title: const Text('Show decimal values'),
            value: s.showDecimals,
            onChanged: (v) => store.updateSettings((s) { s.showDecimals = v; return s; }),
          ),
          ListTile(
            title: const Text('Home messaging language'),
            trailing: DropdownButton<AppLanguage>(
              value: s.language,
              items: AppLanguage.values.map((m) => DropdownMenuItem(value: m, child: Text(m == AppLanguage.english ? 'English' : 'Filipino'))).toList(),
              onChanged: (v) => store.updateSettings((s) { s.language = v ?? s.language; return s; }),
            ),
          ),
          ListTile(
            title: const Text('Base currency'),
            trailing: DropdownButton<String>(
              value: s.baseCurrency,
              items: kSupportedCurrencies.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => store.updateSettings((s) { s.baseCurrency = v ?? s.baseCurrency; return s; }),
            ),
          ),
          SwitchListTile(
            title: const Text('Sounds & haptics'),
            value: s.soundsAndHaptics,
            onChanged: (v) => store.updateSettings((s) { s.soundsAndHaptics = v; return s; }),
          ),
          const Padding(padding: EdgeInsets.fromLTRB(16, 16, 16, 4), child: Text('Privacy & Security', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey))),
          SwitchListTile(
            title: const Text('Hide Wallet balances'),
            value: s.balancesHidden,
            onChanged: (v) => store.updateSettings((s) { s.balancesHidden = v; return s; }),
          ),
          SwitchListTile(
            title: const Text('Biometric lock'),
            subtitle: const Text('Protect the app with Face ID / fingerprint'),
            value: s.biometricLockEnabled,
            onChanged: (v) async {
              if (v) {
                final auth = LocalAuthentication();
                final supported = await auth.isDeviceSupported();
                if (!supported && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Biometric authentication is not available on this device')));
                  return;
                }
              }
              store.updateSettings((s) { s.biometricLockEnabled = v; return s; });
            },
          ),
          const Padding(padding: EdgeInsets.fromLTRB(16, 16, 16, 4), child: Text('Net Worth', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey))),
          SwitchListTile(
            title: const Text('Include debts'),
            value: s.netWorthIncludeDebts,
            onChanged: (v) => store.updateSettings((s) { s.netWorthIncludeDebts = v; return s; }),
          ),
          SwitchListTile(
            title: const Text('Include receivables'),
            value: s.netWorthIncludeReceivables,
            onChanged: (v) => store.updateSettings((s) { s.netWorthIncludeReceivables = v; return s; }),
          ),
          SwitchListTile(
            title: const Text('Include credit card debt'),
            value: s.netWorthIncludeCreditCardDebt,
            onChanged: (v) => store.updateSettings((s) { s.netWorthIncludeCreditCardDebt = v; return s; }),
          ),
          SwitchListTile(
            title: const Text('Show running balance in transaction details'),
            value: s.showRunningBalance,
            onChanged: (v) => store.updateSettings((s) { s.showRunningBalance = v; return s; }),
          ),
          const Padding(padding: EdgeInsets.fromLTRB(16, 16, 16, 4), child: Text('Plus Button', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey))),
          ListTile(
            title: const Text('Tap action'),
            trailing: DropdownButton<PlusButtonAction>(
              value: s.plusButtonTap,
              items: PlusButtonAction.values.map((a) => DropdownMenuItem(value: a, child: Text(a.name))).toList(),
              onChanged: (v) => store.updateSettings((s) { s.plusButtonTap = v ?? s.plusButtonTap; return s; }),
            ),
          ),
          ListTile(
            title: const Text('Hold action'),
            trailing: DropdownButton<PlusButtonAction>(
              value: s.plusButtonHold,
              items: PlusButtonAction.values.map((a) => DropdownMenuItem(value: a, child: Text(a.name))).toList(),
              onChanged: (v) => store.updateSettings((s) { s.plusButtonHold = v ?? s.plusButtonHold; return s; }),
            ),
          ),
          const Padding(padding: EdgeInsets.fromLTRB(16, 16, 16, 4), child: Text('Tarsi Cloud', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey))),
          ListTile(
            title: const Text('Sync, Shared Groups & Cloud AI'),
            subtitle: const Text('Optional subscription for syncing and advanced AI'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TarsiCloudScreen())),
          ),
        ],
      ),
    );
  }
}
