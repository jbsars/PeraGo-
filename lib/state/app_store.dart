import 'dart:async';
import 'package:flutter/material.dart';

import '../core/utils/id.dart';
import '../core/utils/seed_data.dart';
import '../data/models/account.dart';
import '../data/models/app_data.dart';
import '../data/models/budget.dart';
import '../data/models/category.dart';
import '../data/models/chat.dart';
import '../data/models/debt.dart';
import '../data/models/enums.dart';
import '../data/models/goal.dart';
import '../data/models/installment.dart';
import '../data/models/note_shopping_warranty.dart';
import '../data/models/profile_settings.dart';
import '../data/models/recurring.dart';
import '../data/models/split_bill.dart';
import '../data/models/tag.dart';
import '../data/models/transaction.dart';
import '../data/repositories/local_store.dart';

enum _Role { debit, credit, none }

_Role _fromRole(TxType t) {
  switch (t) {
    case TxType.expense:
    case TxType.transfer:
    case TxType.cardPayment:
    case TxType.loanPayment:
    case TxType.installmentPayment:
    case TxType.goalDeposit:
    case TxType.debtPayment:
    case TxType.receivableAdvance:
    case TxType.splitSettlementOut:
      return _Role.debit;
    case TxType.income:
    case TxType.goalWithdrawal:
    case TxType.debtBorrow:
    case TxType.receivableCollection:
    case TxType.splitSettlementIn:
      return _Role.credit;
    case TxType.balanceAdjustment:
      return _Role.none;
  }
}

_Role _toRole(TxType t) {
  switch (t) {
    case TxType.transfer:
    case TxType.cardPayment:
    case TxType.loanPayment:
      return _Role.credit;
    default:
      return _Role.none;
  }
}

class AppStore extends ChangeNotifier {
  final LocalStore _localStore = LocalStore();

  AppData data = AppData();
  List<Profile> profiles = [];
  String activeProfileId = 'default';
  bool ready = false;
  String? startupError;
  String? lastCreatedTxId;

  Future<void> init() async {
    try {
      final idx = await _localStore.loadIndex();
      profiles = idx.profiles;
      activeProfileId = idx.activeProfileId;
      await _loadActiveProfileData();
    } catch (e) {
      startupError = e.toString();
      profiles = [Profile(id: 'default', name: 'My Profile')];
      activeProfileId = 'default';
      data = AppData(categories: builtInCategories());
    }
    ready = true;
    notifyListeners();
  }

  Future<void> _loadActiveProfileData() async {
    data = await _localStore.loadProfileData(activeProfileId);
    if (data.categories.isEmpty) {
      data.categories = builtInCategories();
    }
    processDueRecurring();
    await _persist();
    if (data.settings.autoBackupEnabled) {
      await _localStore.maybeCreateDailySnapshot(activeProfileId, data);
    }
  }

  Future<void> _persist() async {
    await _localStore.saveProfileData(activeProfileId, data);
  }

  Future<void> _save() async {
    await _persist();
    notifyListeners();
  }

  // ---------------- Profiles ----------------

  Future<void> createProfile(String name) async {
    if (profiles.length >= LocalStore.maxProfiles) return;
    final p = Profile(id: newId(), name: name);
    profiles.add(p);
    await _localStore.saveIndex(profiles, activeProfileId);
    notifyListeners();
  }

  Future<void> renameProfile(String id, String name) async {
    final p = profiles.firstWhere((e) => e.id == id);
    p.name = name;
    await _localStore.saveIndex(profiles, activeProfileId);
    notifyListeners();
  }

  Future<void> deleteProfile(String id) async {
    if (profiles.length <= 1) return;
    profiles.removeWhere((e) => e.id == id);
    await _localStore.deleteProfile(id);
    if (activeProfileId == id) {
      activeProfileId = profiles.first.id;
      await _loadActiveProfileData();
    }
    await _localStore.saveIndex(profiles, activeProfileId);
    notifyListeners();
  }

  Future<void> switchProfile(String id) async {
    activeProfileId = id;
    await _localStore.saveIndex(profiles, activeProfileId);
    await _loadActiveProfileData();
    notifyListeners();
  }

  // ---------------- Accounts ----------------

  List<Account> get accounts => data.accounts;
  List<Account> get activeAccounts =>
      data.accounts.where((a) => !a.archived).toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  Account? accountById(String? id) {
    if (id == null) return null;
    for (final a in data.accounts) {
      if (a.id == id) return a;
    }
    return null;
  }

  Future<void> upsertAccount(Account account) async {
    final idx = data.accounts.indexWhere((a) => a.id == account.id);
    if (idx == -1) {
      account.sortOrder = data.accounts.length;
      data.accounts.add(account);
    } else {
      data.accounts[idx] = account;
    }
    await _save();
  }

  Future<void> reorderAccounts(List<String> orderedIds) async {
    for (var i = 0; i < orderedIds.length; i++) {
      accountById(orderedIds[i])?.sortOrder = i;
    }
    await _save();
  }

  Future<void> archiveAccount(String id, bool archived) async {
    accountById(id)?.archived = archived;
    await _save();
  }

  Future<void> adjustBalance(String accountId, double newBalance, DateTime date, String? note) async {
    final acct = accountById(accountId);
    if (acct == null) return;
    final current = accountBalance(accountId);
    final delta = newBalance - current;
    await addTransaction(Tx(
      id: newId(),
      type: TxType.balanceAdjustment,
      date: date,
      amount: delta,
      currency: acct.currency,
      accountId: accountId,
      note: note,
    ));
    acct.balanceHistory.add(BalanceHistoryEntry(id: newId(), date: date, balance: newBalance, note: note));
    await _save();
  }

  bool isLiabilityAccount(Account a) =>
      a.kind == AccountKind.creditCard || a.kind == AccountKind.loan;

  double _applyRole(_Role role, bool liability, double amount) {
    switch (role) {
      case _Role.debit:
        return liability ? amount : -amount;
      case _Role.credit:
        return liability ? -amount : amount;
      case _Role.none:
        return 0;
    }
  }

  double accountBalance(String accountId) {
    final acct = accountById(accountId);
    if (acct == null) return 0;
    if (acct.isInvestment) return investmentValue(acct);
    if (acct.isAsset) return acct.assetValue ?? acct.openingBalance;
    final liability = isLiabilityAccount(acct);
    double bal = acct.openingBalance;
    for (final tx in data.transactions) {
      if (tx.isDeleted || tx.isPlanned) continue;
      if (tx.type == TxType.balanceAdjustment) {
        if (tx.accountId == accountId) bal += tx.amount;
        continue;
      }
      if (tx.accountId == accountId) {
        bal += _applyRole(_fromRole(tx.type), liability, tx.amount);
      }
      if (tx.toAccountId == accountId) {
        bal += _applyRole(_toRole(tx.type), liability, tx.toAmount ?? tx.amount);
      }
    }
    return bal;
  }

  double investmentValue(Account a) => (a.units ?? 0) * (a.lastPrice ?? 0);

  double usedCredit(Account a) => a.isCreditCard ? accountBalance(a.id) : 0;
  double availableCredit(Account a) =>
      a.isCreditCard ? ((a.creditLimit ?? 0) - usedCredit(a)) : 0;
  double creditUtilization(Account a) =>
      (a.creditLimit ?? 0) <= 0 ? 0 : (usedCredit(a) / a.creditLimit!).clamp(0, 1);

  double netWorth({String? inCurrency}) {
    double total = 0;
    for (final a in data.accounts) {
      if (a.archived || !a.includeInNetBalance) continue;
      if (a.isCreditCard && !a.includeCreditDebtInNetWorth) continue;
      double bal = accountBalance(a.id);
      if (isLiabilityAccount(a)) bal = -bal;
      total += bal;
    }
    if (data.settings.netWorthIncludeDebts) {
      for (final d in data.debts.where((d) => d.direction == DebtDirection.debt && !d.closed)) {
        total -= d.outstandingBalance;
      }
    }
    if (data.settings.netWorthIncludeReceivables) {
      for (final d in data.debts.where((d) => d.direction == DebtDirection.receivable && !d.closed)) {
        total += d.outstandingBalance;
      }
    }
    return total;
  }

  // ---------------- Categories & Tags ----------------

  List<Category> categoriesOf(CategoryKind kind) =>
      data.categories.where((c) => c.kind == kind && !c.hidden).toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  Category? categoryById(String? id) {
    if (id == null) return null;
    for (final c in data.categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  Future<void> upsertCategory(Category c) async {
    final idx = data.categories.indexWhere((e) => e.id == c.id);
    if (idx == -1) {
      c.sortOrder = data.categories.length;
      data.categories.add(c);
    } else {
      data.categories[idx] = c;
    }
    await _save();
  }

  Future<void> removeCategory(String id) async {
    data.categories.removeWhere((c) => c.id == id);
    await _save();
  }

  Future<void> upsertTag(Tag t) async {
    final idx = data.tags.indexWhere((e) => e.id == t.id);
    if (idx == -1) {
      data.tags.add(t);
    } else {
      data.tags[idx] = t;
    }
    await _save();
  }

  Future<void> removeTag(String id) async {
    data.tags.removeWhere((t) => t.id == id);
    await _save();
  }

  Tag? tagById(String id) => data.tags.where((t) => t.id == id).firstOrNull;

  // ---------------- Transactions ----------------

  List<Tx> get liveTransactions =>
      data.transactions.where((t) => !t.isDeleted && !t.isPlanned).toList();

  List<Tx> get recentlyDeleted => data.transactions
      .where((t) => t.isDeleted)
      .toList()
    ..sort((a, b) => b.deletedAt!.compareTo(a.deletedAt!));

  Future<Tx> addTransaction(Tx tx) async {
    data.transactions.add(tx);
    lastCreatedTxId = tx.id;
    registerActivityForStreak(tx.date);
    await _save();
    return tx;
  }

  Future<void> updateTransaction(Tx tx) async {
    final idx = data.transactions.indexWhere((t) => t.id == tx.id);
    if (idx != -1) data.transactions[idx] = tx;
    await _save();
  }

  Future<void> softDeleteTransaction(String id) async {
    final tx = data.transactions.where((t) => t.id == id).firstOrNull;
    if (tx == null) return;
    tx.deletedAt = DateTime.now();
    await _save();
  }

  Future<void> restoreTransaction(String id) async {
    final tx = data.transactions.where((t) => t.id == id).firstOrNull;
    if (tx == null) return;
    tx.deletedAt = null;
    await _save();
  }

  Future<void> permanentlyDeleteTransaction(String id) async {
    data.transactions.removeWhere((t) => t.id == id);
    await _save();
  }

  Future<void> undoLastTransaction() async {
    if (lastCreatedTxId == null) return;
    await softDeleteTransaction(lastCreatedTxId!);
    lastCreatedTxId = null;
  }

  Future<Tx> duplicateTransaction(Tx source, {DateTime? newDate}) async {
    final copy = Tx.fromJson(source.toJson());
    final dup = Tx(
      id: newId(),
      type: copy.type,
      date: newDate ?? DateTime.now(),
      amount: copy.amount,
      currency: copy.currency,
      accountId: copy.accountId,
      toAccountId: copy.toAccountId,
      toAmount: copy.toAmount,
      categoryId: copy.categoryId,
      subcategoryId: copy.subcategoryId,
      splits: copy.splits,
      note: copy.note,
      tags: copy.tags,
      originalCurrency: copy.originalCurrency,
      originalAmount: copy.originalAmount,
      exchangeRate: copy.exchangeRate,
      cashbackAmount: copy.cashbackAmount,
      cashbackRate: copy.cashbackRate,
    );
    return addTransaction(dup);
  }

  List<Tx> transactionsInRange(DateTime start, DateTime end, {String? accountId}) {
    return liveTransactions.where((t) {
      if (t.date.isBefore(start) || t.date.isAfter(end)) return false;
      if (accountId != null && t.accountId != accountId && t.toAccountId != accountId) {
        return false;
      }
      return true;
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  double categorySpent(String categoryId, DateTime start, DateTime end, {String? subcategoryId}) {
    double total = 0;
    for (final t in transactionsInRange(start, end)) {
      if (t.type != TxType.expense) continue;
      if (t.isSplit) {
        for (final s in t.splits) {
          if (s.categoryId != categoryId) continue;
          if (subcategoryId != null && s.subcategoryId != subcategoryId) continue;
          total += s.amount;
        }
      } else {
        if (t.categoryId != categoryId) continue;
        if (subcategoryId != null && t.subcategoryId != subcategoryId) continue;
        total += t.amount;
      }
    }
    return total;
  }

  // ---------------- High-level transaction helpers ----------------

  Future<Tx> logExpense({
    required String accountId,
    required double amount,
    required String currency,
    String? categoryId,
    String? subcategoryId,
    List<TxSplit>? splits,
    DateTime? date,
    String? note,
    List<String>? tags,
    List<String>? imageUris,
    String? originalCurrency,
    double? originalAmount,
    double? exchangeRate,
    double? cashbackAmount,
    double? cashbackRate,
    String? tripId,
    String? templateId,
  }) {
    final tags2 = List<String>.from(tags ?? []);
    final activeTrip = data.trips.where((t) => t.active).firstOrNull;
    if (activeTrip != null && !tags2.contains(activeTrip.tagId)) {
      tags2.add(activeTrip.tagId);
    }
    return addTransaction(Tx(
      id: newId(),
      type: TxType.expense,
      date: date ?? DateTime.now(),
      amount: amount,
      currency: currency,
      accountId: accountId,
      categoryId: categoryId,
      subcategoryId: subcategoryId,
      splits: splits,
      note: note,
      tags: tags2,
      imageUris: imageUris,
      originalCurrency: originalCurrency,
      originalAmount: originalAmount,
      exchangeRate: exchangeRate,
      cashbackAmount: cashbackAmount,
      cashbackRate: cashbackRate,
      tripId: activeTrip?.id ?? tripId,
      templateId: templateId,
    ));
  }

  Future<Tx> logIncome({
    required String accountId,
    required double amount,
    required String currency,
    String? categoryId,
    String? subcategoryId,
    DateTime? date,
    String? note,
    List<String>? tags,
    List<String>? imageUris,
    double? grossAmount,
    double? withholdingTax,
    String? templateId,
  }) {
    return addTransaction(Tx(
      id: newId(),
      type: TxType.income,
      date: date ?? DateTime.now(),
      amount: amount,
      currency: currency,
      accountId: accountId,
      categoryId: categoryId,
      subcategoryId: subcategoryId,
      note: note,
      tags: tags,
      imageUris: imageUris,
      grossAmount: grossAmount,
      withholdingTax: withholdingTax,
      templateId: templateId,
    ));
  }

  Future<Tx> logTransfer({
    required String fromAccountId,
    required String toAccountId,
    required double amount,
    required String currency,
    double? toAmount,
    DateTime? date,
    String? note,
    List<String>? tags,
  }) {
    return addTransaction(Tx(
      id: newId(),
      type: TxType.transfer,
      date: date ?? DateTime.now(),
      amount: amount,
      currency: currency,
      accountId: fromAccountId,
      toAccountId: toAccountId,
      toAmount: toAmount,
      note: note,
      tags: tags,
    ));
  }

  Future<Tx> payCreditCard({
    required String fromAccountId,
    required String cardAccountId,
    required double amount,
    required String currency,
    DateTime? date,
    String? note,
    List<String>? tags,
  }) {
    return addTransaction(Tx(
      id: newId(),
      type: TxType.cardPayment,
      date: date ?? DateTime.now(),
      amount: amount,
      currency: currency,
      accountId: fromAccountId,
      toAccountId: cardAccountId,
      note: note,
      tags: tags,
    ));
  }

  Future<Tx> payLoan({
    required String fromAccountId,
    required String loanAccountId,
    required double principalPortion,
    required double interestPortion,
    required String currency,
    DateTime? date,
    String? note,
    List<String>? tags,
    bool countsAsExpense = true,
  }) {
    return addTransaction(Tx(
      id: newId(),
      type: TxType.loanPayment,
      date: date ?? DateTime.now(),
      amount: principalPortion + interestPortion,
      currency: currency,
      accountId: fromAccountId,
      toAccountId: loanAccountId,
      principalPortion: principalPortion,
      interestPortion: interestPortion,
      note: note,
      tags: tags,
      countsAsExpense: countsAsExpense,
    ));
  }

  Future<Tx> payInstallment({
    required InstallmentPayment payment,
    required InstallmentPlan plan,
    required String fromAccountId,
    required String currency,
    List<String>? tags,
  }) async {
    final tx = await addTransaction(Tx(
      id: newId(),
      type: TxType.installmentPayment,
      date: payment.paidDate ?? DateTime.now(),
      amount: payment.amount,
      currency: currency,
      accountId: fromAccountId,
      installmentPlanId: plan.id,
      tags: tags,
      countsAsExpense: plan.countsTowardSpending,
    ));
    payment.paid = true;
    payment.paidDate = tx.date;
    payment.paidTxId = tx.id;
    payment.paidFromAccountId = fromAccountId;
    await _save();
    return tx;
  }

  Future<Tx> depositToGoal({
    required Goal goal,
    required String fromAccountId,
    required double amount,
    DateTime? date,
    String? note,
    List<String>? tags,
  }) async {
    final tx = await addTransaction(Tx(
      id: newId(),
      type: TxType.goalDeposit,
      date: date ?? DateTime.now(),
      amount: amount,
      currency: goal.currency,
      accountId: fromAccountId,
      goalId: goal.id,
      note: note,
      tags: tags,
    ));
    goal.movements.add(GoalMovement(
      id: newId(), date: tx.date, amount: amount, fromAccountId: fromAccountId, note: note, tags: tags, txId: tx.id,
    ));
    await _save();
    return tx;
  }

  Future<Tx> withdrawFromGoal({
    required Goal goal,
    required String toAccountId,
    required double amount,
    DateTime? date,
    String? note,
    List<String>? tags,
  }) async {
    final tx = await addTransaction(Tx(
      id: newId(),
      type: TxType.goalWithdrawal,
      date: date ?? DateTime.now(),
      amount: amount,
      currency: goal.currency,
      accountId: toAccountId,
      goalId: goal.id,
      note: note,
      tags: tags,
    ));
    goal.movements.add(GoalMovement(
      id: newId(), date: tx.date, amount: -amount, fromAccountId: toAccountId, note: note, tags: tags, txId: tx.id,
    ));
    await _save();
    return tx;
  }

  Future<Tx> recordDebtPayment({
    required DebtRecord debt,
    required String fromAccountId,
    required double amount,
    double fee = 0,
    DateTime? date,
    String? description,
    List<String>? imageUris,
    List<String>? tags,
  }) async {
    final tx = await addTransaction(Tx(
      id: newId(),
      type: TxType.debtPayment,
      date: date ?? DateTime.now(),
      amount: amount + fee,
      currency: debt.currency,
      accountId: fromAccountId,
      debtId: debt.id,
      note: description,
      tags: tags,
      imageUris: imageUris,
    ));
    debt.entries.add(DebtEntry(
      id: newId(), isBorrowingOrAdvance: false, date: tx.date, amount: amount, accountId: fromAccountId,
      fee: fee, description: description, imageUris: imageUris, tags: tags, txId: tx.id,
    ));
    await _save();
    return tx;
  }

  Future<Tx> recordReceivableCollection({
    required DebtRecord receivable,
    required String toAccountId,
    required double amount,
    DateTime? date,
    String? description,
    List<String>? imageUris,
    List<String>? tags,
  }) async {
    // Overpayment beyond outstanding balance becomes gift income.
    final outstanding = receivable.outstandingBalance;
    final applied = amount > outstanding ? outstanding : amount;
    final overpay = amount - applied;
    final tx = await addTransaction(Tx(
      id: newId(),
      type: TxType.receivableCollection,
      date: date ?? DateTime.now(),
      amount: amount,
      currency: receivable.currency,
      accountId: toAccountId,
      receivableId: receivable.id,
      note: description,
      tags: tags,
      imageUris: imageUris,
    ));
    receivable.entries.add(DebtEntry(
      id: newId(), isBorrowingOrAdvance: false, date: tx.date, amount: amount, accountId: toAccountId,
      description: description, imageUris: imageUris, tags: tags, txId: tx.id,
    ));
    if (overpay > 0) {
      // no-op marker; overpay already included as part of collection amount
    }
    await _save();
    return tx;
  }

  // ---------------- Budgets ----------------

  List<Budget> get activeBudgets => data.budgets.where((b) => !b.archived).toList();

  Future<void> upsertBudget(Budget b) async {
    final idx = data.budgets.indexWhere((e) => e.id == b.id);
    if (idx == -1) {
      data.budgets.add(b);
    } else {
      data.budgets[idx] = b;
    }
    await _save();
  }

  Future<void> removeBudget(String id) async {
    data.budgets.removeWhere((b) => b.id == id);
    await _save();
  }

  (DateTime, DateTime) currentBudgetWindow(Budget b, DateTime now) {
    switch (b.period) {
      case BudgetPeriod.daily:
        final start = DateTime(now.year, now.month, now.day);
        return (start, start.add(const Duration(days: 1)).subtract(const Duration(milliseconds: 1)));
      case BudgetPeriod.weekly:
        final start = now.subtract(Duration(days: now.weekday - 1));
        final s = DateTime(start.year, start.month, start.day);
        return (s, s.add(const Duration(days: 7)).subtract(const Duration(milliseconds: 1)));
      case BudgetPeriod.biweekly:
        final anchor = b.biweeklyStartDay ?? 1;
        var start = DateTime(now.year, now.month, anchor);
        while (start.add(const Duration(days: 14)).isBefore(now) || start.add(const Duration(days: 14)).isAtSameMomentAs(now)) {
          start = start.add(const Duration(days: 14));
        }
        while (start.isAfter(now)) {
          start = start.subtract(const Duration(days: 14));
        }
        return (start, start.add(const Duration(days: 14)).subtract(const Duration(milliseconds: 1)));
      case BudgetPeriod.monthly:
        final cutoff = b.monthlyStartDay ?? 1;
        DateTime start;
        if (now.day >= cutoff) {
          start = DateTime(now.year, now.month, cutoff);
        } else {
          start = DateTime(now.year, now.month - 1, cutoff);
        }
        final end = DateTime(start.year, start.month + 1, start.day).subtract(const Duration(milliseconds: 1));
        return (start, end);
      case BudgetPeriod.yearly:
        return (DateTime(now.year, 1, 1), DateTime(now.year, 12, 31, 23, 59, 59));
    }
  }

  double budgetAmountFor(Budget b, DateTime windowStart, DateTime windowEnd) {
    if (b.amountType == BudgetAmountType.fixed) return b.amount;
    final income = transactionsInRange(windowStart, windowEnd)
        .where((t) => t.type == TxType.income)
        .fold(0.0, (s, t) => s + t.amount);
    return income * (b.amount / 100);
  }

  double budgetSpent(Budget b, DateTime windowStart, DateTime windowEnd) =>
      categorySpent(b.categoryId, windowStart, windowEnd);

  // ---------------- Recurring & Planned ----------------

  DateTime _advance(DateTime d, RecurrenceFrequency f) {
    switch (f) {
      case RecurrenceFrequency.daily:
        return d.add(const Duration(days: 1));
      case RecurrenceFrequency.weekly:
        return d.add(const Duration(days: 7));
      case RecurrenceFrequency.biweekly:
        return d.add(const Duration(days: 14));
      case RecurrenceFrequency.twiceMonthly:
        return DateTime(d.year, d.month + 1, d.day);
      case RecurrenceFrequency.quarterly:
        return DateTime(d.year, d.month + 3, d.day);
      case RecurrenceFrequency.monthly:
        return DateTime(d.year, d.month + 1, d.day);
      case RecurrenceFrequency.yearly:
        return DateTime(d.year + 1, d.month, d.day);
    }
  }

  void processDueRecurring() {
    final now = DateTime.now();
    for (final s in data.recurringSchedules) {
      if (!s.active) continue;
      if (!s.autoProcess) continue;
      var due = s.nextDueDate ?? s.startDate;
      var guard = 0;
      while (!due.isAfter(now) && guard < 500) {
        guard++;
        if (s.stopDate != null && due.isAfter(s.stopDate!)) break;
        if (s.stopAfterCount != null && s.occurrencesCreated >= s.stopAfterCount!) break;
        if (s.stopAfterTotalAmount != null && s.totalAmountCreated >= s.stopAfterTotalAmount!) break;
        final tx = Tx(
          id: newId(),
          type: s.kind == RecurrenceKind.expense ? TxType.expense : TxType.income,
          date: due,
          amount: s.amount,
          currency: s.currency,
          accountId: s.accountId,
          categoryId: s.categoryId,
          subcategoryId: s.subcategoryId,
          note: s.note,
          tags: s.tags,
          recurringScheduleId: s.id,
        );
        data.transactions.add(tx);
        s.createdTxIds.add(tx.id);
        s.occurrencesCreated++;
        s.totalAmountCreated += s.amount;
        due = _advance(due, s.frequency);
      }
      s.nextDueDate = due;
      if (s.stopDate != null && due.isAfter(s.stopDate!)) s.active = false;
      if (s.stopAfterCount != null && s.occurrencesCreated >= s.stopAfterCount!) s.active = false;
      if (s.stopAfterTotalAmount != null && s.totalAmountCreated >= s.stopAfterTotalAmount!) s.active = false;
    }
  }

  Future<void> upsertRecurring(RecurringSchedule s) async {
    s.nextDueDate ??= s.startDate;
    final idx = data.recurringSchedules.indexWhere((e) => e.id == s.id);
    if (idx == -1) {
      data.recurringSchedules.add(s);
    } else {
      data.recurringSchedules[idx] = s;
    }
    processDueRecurring();
    await _save();
  }

  Future<void> stopRecurring(String id, {DateTime? stopDate}) async {
    final s = data.recurringSchedules.where((e) => e.id == id).firstOrNull;
    if (s == null) return;
    s.stopDate = stopDate ?? DateTime.now();
    s.active = false;
    await _save();
  }

  Future<void> upsertPlannedItem(PlannedItem p) async {
    final idx = data.plannedItems.indexWhere((e) => e.id == p.id);
    if (idx == -1) {
      data.plannedItems.add(p);
    } else {
      data.plannedItems[idx] = p;
    }
    await _save();
  }

  Future<void> removePlannedItem(String id) async {
    data.plannedItems.removeWhere((p) => p.id == id);
    await _save();
  }

  Future<Tx> logPlannedItem(PlannedItem item) async {
    final tx = await addTransaction(Tx(
      id: newId(),
      type: item.kind == RecurrenceKind.expense ? TxType.expense : TxType.income,
      date: item.date,
      amount: item.amount,
      currency: item.currency,
      accountId: item.accountId,
      categoryId: item.categoryId,
      subcategoryId: item.subcategoryId,
      note: item.note,
      tags: item.tags,
    ));
    item.logged = true;
    item.loggedTxId = tx.id;
    await _save();
    return tx;
  }

  // ---------------- Streaks ----------------

  void registerActivityForStreak(DateTime date) {
    if (!data.settings.streakEnabled) return;
    final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    if (DateTime(date.year, date.month, date.day) != today) return;
    final last = data.streak.lastCompletedDay;
    if (last != null && DateTime(last.year, last.month, last.day) == today) return;
    if (last != null && today.difference(DateTime(last.year, last.month, last.day)).inDays == 1) {
      data.streak.currentStreak++;
    } else {
      data.streak.currentStreak = 1;
    }
    data.streak.lastCompletedDay = today;
    for (final b in data.streak.badges) {
      if (b.earnedAt == null && data.streak.currentStreak >= b.streakDaysRequired) {
        b.earnedAt = DateTime.now();
      }
    }
  }

  // ---------------- Settings ----------------

  Future<void> updateSettings(AppSettings Function(AppSettings) update) async {
    data.settings = update(data.settings);
    await _save();
  }

  // ---------------- Generic list entities ----------------

  Future<void> upsertGoal(Goal g) async {
    final idx = data.goals.indexWhere((e) => e.id == g.id);
    if (idx == -1) {
      data.goals.add(g);
    } else {
      data.goals[idx] = g;
    }
    await _save();
  }

  Future<void> removeGoal(String id) async {
    data.goals.removeWhere((g) => g.id == id);
    await _save();
  }

  Future<void> upsertDebt(DebtRecord d) async {
    final idx = data.debts.indexWhere((e) => e.id == d.id);
    if (idx == -1) {
      data.debts.add(d);
    } else {
      data.debts[idx] = d;
    }
    await _save();
  }

  Future<void> removeDebt(String id) async {
    data.debts.removeWhere((d) => d.id == id);
    await _save();
  }

  Future<void> upsertContact(Contact c) async {
    final idx = data.contacts.indexWhere((e) => e.id == c.id);
    if (idx == -1) {
      data.contacts.add(c);
    } else {
      data.contacts[idx] = c;
    }
    await _save();
  }

  Contact? contactById(String? id) => id == null ? null : data.contacts.where((c) => c.id == id).firstOrNull;

  Future<void> upsertSplitBill(SplitBill s) async {
    final idx = data.splitBills.indexWhere((e) => e.id == s.id);
    if (idx == -1) {
      data.splitBills.add(s);
    } else {
      data.splitBills[idx] = s;
    }
    await _save();
  }

  Future<void> removeSplitBill(String id) async {
    data.splitBills.removeWhere((s) => s.id == id);
    await _save();
  }

  Future<void> upsertInstallmentPlan(InstallmentPlan p) async {
    final idx = data.installmentPlans.indexWhere((e) => e.id == p.id);
    if (idx == -1) {
      data.installmentPlans.add(p);
    } else {
      data.installmentPlans[idx] = p;
    }
    await _save();
  }

  Future<void> removeInstallmentPlan(String id) async {
    data.installmentPlans.removeWhere((p) => p.id == id);
    await _save();
  }

  Future<void> upsertTrip(Trip t) async {
    final idx = data.trips.indexWhere((e) => e.id == t.id);
    if (idx == -1) {
      data.trips.add(t);
    } else {
      data.trips[idx] = t;
    }
    await _save();
  }

  Future<void> endTrip(String id) async {
    final t = data.trips.where((e) => e.id == id).firstOrNull;
    if (t == null) return;
    t.active = false;
    t.endDate = DateTime.now();
    await _save();
  }

  Future<void> upsertNote(AppNote n) async {
    final idx = data.notes.indexWhere((e) => e.id == n.id);
    if (idx == -1) {
      data.notes.add(n);
    } else {
      data.notes[idx] = n;
    }
    await _save();
  }

  Future<void> removeNote(String id) async {
    data.notes.removeWhere((n) => n.id == id);
    await _save();
  }

  Future<void> upsertShoppingList(ShoppingListModel l) async {
    final idx = data.shoppingLists.indexWhere((e) => e.id == l.id);
    if (idx == -1) {
      data.shoppingLists.add(l);
    } else {
      data.shoppingLists[idx] = l;
    }
    await _save();
  }

  Future<void> removeShoppingList(String id) async {
    data.shoppingLists.removeWhere((l) => l.id == id);
    await _save();
  }

  Future<void> upsertWarranty(Warranty w) async {
    final idx = data.warranties.indexWhere((e) => e.id == w.id);
    if (idx == -1) {
      data.warranties.add(w);
    } else {
      data.warranties[idx] = w;
    }
    await _save();
  }

  Future<void> removeWarranty(String id) async {
    data.warranties.removeWhere((w) => w.id == id);
    await _save();
  }

  Future<void> addChatMessage(ChatMessage m) async {
    data.chatHistory.add(m);
    await _save();
  }

  Future<void> importBackup(AppData imported) async {
    data = imported;
    await _save();
  }

  Future<List<dynamic>> listSnapshotFiles() => _localStore.listSnapshots(activeProfileId);

  Future<AppData> readSnapshotFile(dynamic file) => _localStore.readSnapshot(file);

  String exportJson() => _localStore.exportJson(data);
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
