import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../core/utils/id.dart';
import '../../data/models/chat.dart';
import '../../data/models/enums.dart';
import '../../state/app_store.dart';
import '../transactions/transaction_detail_screen.dart';
import 'offline_parser.dart';

class TarsiChatScreen extends StatefulWidget {
  const TarsiChatScreen({super.key});

  @override
  State<TarsiChatScreen> createState() => _TarsiChatScreenState();
}

class _TarsiChatScreenState extends State<TarsiChatScreen> {
  final _ctrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  List<ParsedIntent>? _pendingIntents;

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(_scrollCtrl.position.maxScrollExtent, duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
      }
    });
  }

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    final store = context.read<AppStore>();
    _ctrl.clear();
    await store.addChatMessage(ChatMessage(id: newId(), sender: ChatSender.user, text: text));

    final answer = _tryAnswerQuery(text, store);
    if (answer != null) {
      await store.addChatMessage(ChatMessage(id: newId(), sender: ChatSender.tarsi, text: answer));
      _scrollToBottom();
      return;
    }

    final intents = parseOfflineMessage(text, store);
    if (intents.isEmpty) {
      await store.addChatMessage(ChatMessage(
        id: newId(),
        sender: ChatSender.tarsi,
        text: "I couldn't quite catch that. Try something like \"spent 250 on groceries\" or \"received 5000 salary\".",
      ));
      _scrollToBottom();
      return;
    }

    setState(() => _pendingIntents = intents);
    final summary = intents.map((i) => '${i.type.name}: ${formatMoney(i.amount, i.account?.currency ?? store.data.settings.baseCurrency)}${i.category != null ? ' (${i.category!.name})' : ''}').join('\n');
    await store.addChatMessage(ChatMessage(id: newId(), sender: ChatSender.tarsi, text: 'Here\'s what I found:\n$summary\n\nConfirm to save?', pendingConfirmation: true));
    _scrollToBottom();
  }

  String? _tryAnswerQuery(String text, AppStore store) {
    final lower = text.toLowerCase();
    final cur = store.data.settings.baseCurrency;
    if (lower.contains('net worth')) {
      return 'Your net worth is ${formatMoney(store.netWorth(), cur)}.';
    }
    if (lower.contains('balance')) {
      for (final a in store.activeAccounts) {
        if (lower.contains(a.name.toLowerCase())) {
          return '${a.name} balance: ${formatMoney(store.accountBalance(a.id), a.currency)}.';
        }
      }
      final lines = store.activeAccounts.map((a) => '${a.name}: ${formatMoney(store.accountBalance(a.id), a.currency)}').join('\n');
      return lines.isEmpty ? 'You don\'t have any accounts yet.' : 'Here are your balances:\n$lines';
    }
    if (lower.contains('how much') && lower.contains('spen')) {
      final now = DateTime.now();
      final start = DateTime(now.year, now.month, 1);
      final total = store.transactionsInRange(start, now).where((t) => t.type == TxType.expense).fold(0.0, (s, t) => s + t.amount);
      return 'You\'ve spent ${formatMoney(total, cur)} so far this month.';
    }
    if (lower.contains('budget')) {
      final now = DateTime.now();
      final lines = store.activeBudgets.map((b) {
        final cat = store.categoryById(b.categoryId);
        final (start, end) = store.currentBudgetWindow(b, now);
        final amount = store.budgetAmountFor(b, start, end);
        final spent = store.budgetSpent(b, start, end);
        return '${cat?.name}: ${formatMoney(spent, cur)} / ${formatMoney(amount, cur)}';
      }).join('\n');
      return lines.isEmpty ? 'You haven\'t set up any budgets yet.' : lines;
    }
    return null;
  }

  Future<void> _confirmPending() async {
    final store = context.read<AppStore>();
    final intents = _pendingIntents;
    if (intents == null) return;
    final createdIds = <String>[];
    for (final i in intents) {
      if (i.account == null) continue;
      switch (i.type) {
        case TxType.expense:
          final tx = await store.logExpense(accountId: i.account!.id, amount: i.amount, currency: i.account!.currency, categoryId: i.category?.id, note: i.raw);
          createdIds.add(tx.id);
          break;
        case TxType.income:
          final tx = await store.logIncome(accountId: i.account!.id, amount: i.amount, currency: i.account!.currency, categoryId: i.category?.id, note: i.raw);
          createdIds.add(tx.id);
          break;
        case TxType.transfer:
          if (i.toAccount != null) {
            final tx = await store.logTransfer(fromAccountId: i.account!.id, toAccountId: i.toAccount!.id, amount: i.amount, currency: i.account!.currency, note: i.raw);
            createdIds.add(tx.id);
          }
          break;
        case TxType.cardPayment:
          break;
        default:
          break;
      }
    }
    await store.addChatMessage(ChatMessage(id: newId(), sender: ChatSender.tarsi, text: 'Saved! You can undo this from the message.', createdTxIds: createdIds));
    setState(() => _pendingIntents = null);
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final messages = store.data.chatHistory;

    return Scaffold(
      appBar: AppBar(title: const Text('Tarsi Chat')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              itemBuilder: (_, i) => _bubble(context, store, messages[i], i == messages.length - 1),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    decoration: const InputDecoration(hintText: 'Ask Tarsi or log a transaction…'),
                    onSubmitted: (_) => _send(),
                  ),
                ),
                IconButton.filled(onPressed: _send, icon: const Icon(Icons.send)),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bubble(BuildContext context, AppStore store, ChatMessage m, bool isLast) {
    final isUser = m.sender == ChatSender.user;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(12),
        constraints: const BoxConstraints(maxWidth: 280),
        decoration: BoxDecoration(
          color: isUser ? Theme.of(context).colorScheme.primaryContainer : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(m.text),
            if (m.pendingConfirmation && isLast && _pendingIntents != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(children: [
                  FilledButton(onPressed: _confirmPending, child: const Text('Confirm')),
                  const SizedBox(width: 8),
                  TextButton(onPressed: () => setState(() => _pendingIntents = null), child: const Text('Cancel')),
                ]),
              ),
            if (m.createdTxIds.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(spacing: 8, children: [
                  TextButton(
                    onPressed: () async {
                      for (final id in m.createdTxIds) {
                        await store.softDeleteTransaction(id);
                      }
                      m.createdTxIds.clear();
                    },
                    child: const Text('Undo'),
                  ),
                  if (m.createdTxIds.length == 1)
                    TextButton(
                      onPressed: () {
                        final tx = store.data.transactions.where((t) => t.id == m.createdTxIds.first).firstOrNull;
                        if (tx != null) Navigator.push(context, MaterialPageRoute(builder: (_) => TransactionDetailScreen(tx: tx)));
                      },
                      child: const Text('Open'),
                    ),
                ]),
              ),
          ],
        ),
      ),
    );
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
