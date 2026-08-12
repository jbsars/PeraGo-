import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models/enums.dart';
import '../state/app_store.dart';
import 'budgets/budgets_home_screen.dart';
import 'history/history_screen.dart';
import 'home/home_screen.dart';
import 'more/more_screen.dart';
import 'transactions/add_transaction_screen.dart';
import 'wallet/wallet_screen.dart';

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  final _screens = const [
    HomeScreen(),
    WalletScreen(),
    HistoryScreen(),
    BudgetsHomeScreen(),
    MoreScreen(),
  ];

  void _onPlusTap() {
    final store = context.read<AppStore>();
    final action = store.data.settings.plusButtonTap;
    _handlePlusAction(action);
  }

  void _onPlusLongPress() {
    final store = context.read<AppStore>();
    final action = store.data.settings.plusButtonHold;
    _handlePlusAction(action);
  }

  void _handlePlusAction(PlusButtonAction action) {
    switch (action) {
      case PlusButtonAction.expense:
        Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => const AddTransactionScreen(type: TxType.expense),
        ));
        break;
      case PlusButtonAction.income:
        Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => const AddTransactionScreen(type: TxType.income),
        ));
        break;
      case PlusButtonAction.transfer:
        Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => const AddTransactionScreen(type: TxType.transfer),
        ));
        break;
      case PlusButtonAction.chat:
        setState(() => _index = 4);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      floatingActionButton: GestureDetector(
        onLongPress: _onPlusLongPress,
        child: FloatingActionButton(
          onPressed: _onPlusTap,
          child: const Icon(Icons.add),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.account_balance_wallet_rounded), label: 'Wallet'),
          NavigationDestination(icon: Icon(Icons.receipt_long_rounded), label: 'History'),
          NavigationDestination(icon: Icon(Icons.pie_chart_rounded), label: 'Budgets'),
          NavigationDestination(icon: Icon(Icons.apps_rounded), label: 'More'),
        ],
      ),
    );
  }
}
