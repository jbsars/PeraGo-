import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models/enums.dart';
import '../state/app_store.dart';
import 'home/home_screen.dart';
import 'reports/reports_screen.dart';
import 'tarsi/tarsi_chat_screen.dart';
import 'tarsi/tarsi_coach_screen.dart';
import 'transactions/add_transaction_screen.dart';
import 'wallet/wallet_screen.dart';

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _tab = 0;

  final _screens = const [
    HomeScreen(),
    WalletScreen(),
    ReportsScreen(),
    TarsiCoachScreen(),
  ];

  // Nav destinations are Home, Wallet, Log, Stats, Coach. "Log" (index 2)
  // is an action shortcut, not a real tab, so it is excluded from _screens.
  static const _navLabels = ['Home', 'Wallet', 'Log', 'Stats', 'Coach'];
  static const _navIcons = [
    Icons.home_rounded,
    Icons.account_balance_wallet_rounded,
    Icons.add_circle_rounded,
    Icons.insights_rounded,
    Icons.school_rounded,
  ];

  int get _selectedNavIndex => _tab < 2 ? _tab : _tab + 1;

  void _onDestinationSelected(int navIndex) {
    if (navIndex == 2) {
      final action = context.read<AppStore>().data.settings.plusButtonTap;
      _openLog(action);
      return;
    }
    setState(() => _tab = navIndex < 2 ? navIndex : navIndex - 1);
  }

  void _openLog(PlusButtonAction action) {
    if (action == PlusButtonAction.chat) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const TarsiChatScreen()));
      return;
    }
    final type = switch (action) {
      PlusButtonAction.income => TxType.income,
      PlusButtonAction.transfer => TxType.transfer,
      _ => TxType.expense,
    };
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => AddTransactionScreen(type: type)));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _tab, children: _screens),
      bottomNavigationBar: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            decoration: BoxDecoration(
              color: scheme.surfaceContainer.withValues(alpha: 0.85),
              border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.08))),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: SafeArea(
              top: false,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(5, (i) {
                  final selected = _selectedNavIndex == i;
                  return _NavItem(
                    icon: _navIcons[i],
                    label: _navLabels[i],
                    selected: selected,
                    onTap: () => _onDestinationSelected(i),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({required this.icon, required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = selected ? scheme.primary : scheme.onSurfaceVariant;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: selected ? 1.08 : 1.0,
        duration: const Duration(milliseconds: 150),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? scheme.primary.withValues(alpha: 0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: selected ? Border.all(color: scheme.primary.withValues(alpha: 0.2)) : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
