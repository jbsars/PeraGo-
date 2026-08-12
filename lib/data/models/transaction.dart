import 'enums.dart';

class TxSplit {
  final String id;
  String? categoryId;
  String? subcategoryId;
  double amount;
  String? note;

  TxSplit({
    required this.id,
    this.categoryId,
    this.subcategoryId,
    required this.amount,
    this.note,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'categoryId': categoryId,
        'subcategoryId': subcategoryId,
        'amount': amount,
        'note': note,
      };

  factory TxSplit.fromJson(Map<String, dynamic> j) => TxSplit(
        id: j['id'],
        categoryId: j['categoryId'],
        subcategoryId: j['subcategoryId'],
        amount: (j['amount'] as num).toDouble(),
        note: j['note'],
      );
}

/// Unified money-movement record. Covers expenses, income, transfers,
/// credit-card payments, loan payments, installment payments, goal
/// deposits/withdrawals, debt borrow/pay, receivable advance/collect,
/// split-bill settlements, and balance adjustments.
class Tx {
  final String id;
  TxType type;
  DateTime date;
  double amount; // in account currency, positive magnitude
  String currency;
  String? accountId;
  String? toAccountId; // transfers, card payments, loan payments, goal moves
  double? toAmount; // credited amount in toAccountId's currency, if different
  String? categoryId;
  String? subcategoryId;
  List<TxSplit> splits;
  String? note;
  List<String> tags;
  List<String> imageUris;

  // Foreign currency
  String? originalCurrency;
  double? originalAmount;
  double? exchangeRate;
  bool rateIsManual;

  // Income specifics
  double? grossAmount;
  double? withholdingTax;

  // Cashback
  double? cashbackAmount;
  double? cashbackRate;

  // Linked entities
  String? loanPrincipalPortion;
  double? principalPortion;
  double? interestPortion;
  String? goalId;
  String? debtId;
  String? receivableId;
  String? installmentPlanId;
  String? recurringScheduleId;
  String? tripId;
  String? splitBillId;
  String? contactId;
  String? templateId;

  bool isPlanned; // future one-time item not yet logged
  bool countsAsExpense; // for loan/installment toggle
  bool excludedFromBudget;

  DateTime createdAt;
  DateTime? deletedAt; // soft delete -> Recently Deleted

  Tx({
    required this.id,
    required this.type,
    required this.date,
    required this.amount,
    required this.currency,
    this.accountId,
    this.toAccountId,
    this.toAmount,
    this.categoryId,
    this.subcategoryId,
    List<TxSplit>? splits,
    this.note,
    List<String>? tags,
    List<String>? imageUris,
    this.originalCurrency,
    this.originalAmount,
    this.exchangeRate,
    this.rateIsManual = false,
    this.grossAmount,
    this.withholdingTax,
    this.cashbackAmount,
    this.cashbackRate,
    this.loanPrincipalPortion,
    this.principalPortion,
    this.interestPortion,
    this.goalId,
    this.debtId,
    this.receivableId,
    this.installmentPlanId,
    this.recurringScheduleId,
    this.tripId,
    this.splitBillId,
    this.contactId,
    this.templateId,
    this.isPlanned = false,
    this.countsAsExpense = true,
    this.excludedFromBudget = false,
    DateTime? createdAt,
    this.deletedAt,
  })  : splits = splits ?? [],
        tags = tags ?? [],
        imageUris = imageUris ?? [],
        createdAt = createdAt ?? DateTime.now();

  bool get isDeleted => deletedAt != null;
  bool get isSplit => splits.isNotEmpty;

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'date': date.toIso8601String(),
        'amount': amount,
        'currency': currency,
        'accountId': accountId,
        'toAccountId': toAccountId,
        'toAmount': toAmount,
        'categoryId': categoryId,
        'subcategoryId': subcategoryId,
        'splits': splits.map((e) => e.toJson()).toList(),
        'note': note,
        'tags': tags,
        'imageUris': imageUris,
        'originalCurrency': originalCurrency,
        'originalAmount': originalAmount,
        'exchangeRate': exchangeRate,
        'rateIsManual': rateIsManual,
        'grossAmount': grossAmount,
        'withholdingTax': withholdingTax,
        'cashbackAmount': cashbackAmount,
        'cashbackRate': cashbackRate,
        'principalPortion': principalPortion,
        'interestPortion': interestPortion,
        'goalId': goalId,
        'debtId': debtId,
        'receivableId': receivableId,
        'installmentPlanId': installmentPlanId,
        'recurringScheduleId': recurringScheduleId,
        'tripId': tripId,
        'splitBillId': splitBillId,
        'contactId': contactId,
        'templateId': templateId,
        'isPlanned': isPlanned,
        'countsAsExpense': countsAsExpense,
        'excludedFromBudget': excludedFromBudget,
        'createdAt': createdAt.toIso8601String(),
        'deletedAt': deletedAt?.toIso8601String(),
      };

  factory Tx.fromJson(Map<String, dynamic> j) => Tx(
        id: j['id'],
        type: TxType.values.byName(j['type']),
        date: DateTime.parse(j['date']),
        amount: (j['amount'] as num).toDouble(),
        currency: j['currency'],
        accountId: j['accountId'],
        toAccountId: j['toAccountId'],
        toAmount: (j['toAmount'] as num?)?.toDouble(),
        categoryId: j['categoryId'],
        subcategoryId: j['subcategoryId'],
        splits: (j['splits'] as List?)
                ?.map((e) => TxSplit.fromJson(e))
                .toList() ??
            [],
        note: j['note'],
        tags: (j['tags'] as List?)?.cast<String>() ?? [],
        imageUris: (j['imageUris'] as List?)?.cast<String>() ?? [],
        originalCurrency: j['originalCurrency'],
        originalAmount: (j['originalAmount'] as num?)?.toDouble(),
        exchangeRate: (j['exchangeRate'] as num?)?.toDouble(),
        rateIsManual: j['rateIsManual'] ?? false,
        grossAmount: (j['grossAmount'] as num?)?.toDouble(),
        withholdingTax: (j['withholdingTax'] as num?)?.toDouble(),
        cashbackAmount: (j['cashbackAmount'] as num?)?.toDouble(),
        cashbackRate: (j['cashbackRate'] as num?)?.toDouble(),
        principalPortion: (j['principalPortion'] as num?)?.toDouble(),
        interestPortion: (j['interestPortion'] as num?)?.toDouble(),
        goalId: j['goalId'],
        debtId: j['debtId'],
        receivableId: j['receivableId'],
        installmentPlanId: j['installmentPlanId'],
        recurringScheduleId: j['recurringScheduleId'],
        tripId: j['tripId'],
        splitBillId: j['splitBillId'],
        contactId: j['contactId'],
        templateId: j['templateId'],
        isPlanned: j['isPlanned'] ?? false,
        countsAsExpense: j['countsAsExpense'] ?? true,
        excludedFromBudget: j['excludedFromBudget'] ?? false,
        createdAt: j['createdAt'] != null
            ? DateTime.parse(j['createdAt'])
            : DateTime.now(),
        deletedAt:
            j['deletedAt'] != null ? DateTime.parse(j['deletedAt']) : null,
      );

  Tx copyWith({DateTime? deletedAt, bool clearDeletedAt = false}) {
    final t = Tx.fromJson(toJson());
    if (clearDeletedAt) {
      t.deletedAt = null;
    } else if (deletedAt != null) {
      t.deletedAt = deletedAt;
    }
    return t;
  }
}

class TxTemplate {
  final String id;
  String name;
  TxType type;
  double amount;
  String currency;
  String? accountId;
  String? categoryId;
  String? subcategoryId;
  String? note;
  List<String> tags;

  TxTemplate({
    required this.id,
    required this.name,
    required this.type,
    required this.amount,
    required this.currency,
    this.accountId,
    this.categoryId,
    this.subcategoryId,
    this.note,
    List<String>? tags,
  }) : tags = tags ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type.name,
        'amount': amount,
        'currency': currency,
        'accountId': accountId,
        'categoryId': categoryId,
        'subcategoryId': subcategoryId,
        'note': note,
        'tags': tags,
      };

  factory TxTemplate.fromJson(Map<String, dynamic> j) => TxTemplate(
        id: j['id'],
        name: j['name'],
        type: TxType.values.byName(j['type']),
        amount: (j['amount'] as num).toDouble(),
        currency: j['currency'],
        accountId: j['accountId'],
        categoryId: j['categoryId'],
        subcategoryId: j['subcategoryId'],
        note: j['note'],
        tags: (j['tags'] as List?)?.cast<String>() ?? [],
      );
}
