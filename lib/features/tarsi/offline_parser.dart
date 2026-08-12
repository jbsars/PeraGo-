import '../../data/models/account.dart';
import '../../data/models/category.dart';
import '../../data/models/enums.dart';
import '../../state/app_store.dart';

class ParsedIntent {
  final TxType type;
  final double amount;
  Account? account;
  Account? toAccount;
  Category? category;
  final String raw;

  ParsedIntent({required this.type, required this.amount, this.account, this.toAccount, this.category, required this.raw});
}

final _amountRegex = RegExp(r'([0-9][0-9,]*(?:\.[0-9]+)?)');

List<ParsedIntent> parseOfflineMessage(String message, AppStore store) {
  final segments = message.split(RegExp(r'\band\b|\n|;'));
  final results = <ParsedIntent>[];
  for (final seg in segments) {
    final trimmed = seg.trim();
    if (trimmed.isEmpty) continue;
    final intent = _parseSegment(trimmed, store);
    if (intent != null) results.add(intent);
  }
  return results;
}

ParsedIntent? _parseSegment(String text, AppStore store) {
  final lower = text.toLowerCase();
  final amountMatch = _amountRegex.firstMatch(lower);
  if (amountMatch == null) return null;
  final amount = double.tryParse(amountMatch.group(1)!.replaceAll(',', ''));
  if (amount == null || amount <= 0) return null;

  TxType type = TxType.expense;
  const incomeWords = ['received', 'got', 'earned', 'income', 'salary', 'deposit received', 'refund'];
  const transferWords = ['transfer', 'moved', 'move'];
  const cardWords = ['pay credit card', 'pay card', 'card payment', 'paid my card'];

  if (cardWords.any(lower.contains)) {
    type = TxType.cardPayment;
  } else if (transferWords.any(lower.contains)) {
    type = TxType.transfer;
  } else if (incomeWords.any(lower.contains)) {
    type = TxType.income;
  } else {
    type = TxType.expense;
  }

  Account? findAccount(String haystack) {
    for (final a in store.activeAccounts) {
      if (haystack.contains(a.name.toLowerCase())) return a;
    }
    return null;
  }

  Account? account;
  Account? toAccount;

  if (type == TxType.transfer) {
    final fromMatch = RegExp(r'from\s+([a-z0-9 ]+?)(\s+to\s+|$)').firstMatch(lower);
    final toMatch = RegExp(r'to\s+([a-z0-9 ]+?)$').firstMatch(lower);
    if (fromMatch != null) account = findAccount(fromMatch.group(1) ?? '');
    if (toMatch != null) toAccount = findAccount(toMatch.group(1) ?? '');
    account ??= findAccount(lower);
  } else {
    final fromMatch = RegExp(r'(?:from|using|with)\s+([a-z0-9 ]+)$').firstMatch(lower);
    if (fromMatch != null) account = findAccount(fromMatch.group(1) ?? '');
    account ??= findAccount(lower);
  }
  account ??= store.activeAccounts.isNotEmpty ? store.activeAccounts.first : null;

  Category? category;
  if (type == TxType.expense || type == TxType.income) {
    final kind = type == TxType.expense ? CategoryKind.expense : CategoryKind.income;
    for (final c in store.categoriesOf(kind)) {
      if (lower.contains(c.name.toLowerCase())) {
        category = c;
        break;
      }
      for (final s in c.subcategories) {
        if (lower.contains(s.name.toLowerCase())) {
          category = c;
          break;
        }
      }
      if (category != null) break;
    }
  }

  return ParsedIntent(type: type, amount: amount, account: account, toAccount: toAccount, category: category, raw: text);
}
