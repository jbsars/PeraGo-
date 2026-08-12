import 'enums.dart';

class BalanceHistoryEntry {
  final String id;
  final DateTime date;
  final double balance;
  final String? note;

  BalanceHistoryEntry({
    required this.id,
    required this.date,
    required this.balance,
    this.note,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'balance': balance,
        'note': note,
      };

  factory BalanceHistoryEntry.fromJson(Map<String, dynamic> j) =>
      BalanceHistoryEntry(
        id: j['id'],
        date: DateTime.parse(j['date']),
        balance: (j['balance'] as num).toDouble(),
        note: j['note'],
      );
}

/// Unified account model covering cash/debit/bank/e-wallet/credit
/// card/loan/asset/stock/crypto accounts. Type-specific fields are
/// nullable and only populated for the relevant [kind].
class Account {
  final String id;
  String name;
  AccountKind kind;
  String currency;
  double openingBalance;
  String? group;
  String icon;
  String color;
  bool includeInNetBalance;
  bool archived;
  int sortOrder;
  String? notes;
  List<String> photoUris;
  String? qrImageUri;
  List<BalanceHistoryEntry> balanceHistory;

  // Debit/bank extras
  double? maintainingBalance;
  double? interestRate;
  String? interestFrequency; // e.g. monthly, quarterly, annually
  bool? withholdingTaxOnInterest;

  // Credit card extras
  double? creditLimit;
  int? statementDay; // day of month
  int? paymentDueDay; // day of month
  bool showUsedCreditInWallet; // else show running balance
  bool includeCreditDebtInNetWorth;

  // Loan extras
  double? principal;
  double? loanInterestRate;
  InterestType? loanInterestType;
  double? loanPaymentAmount;
  int? loanTermMonths;
  DateTime? loanStartDate;
  int? loanDueDay; // custom due date, else regular
  bool loanPaymentsCountAsExpense;
  bool loanArchivedComplete;

  // Asset extras
  double? assetValue;
  double? annualAppreciationRate;

  // Investment extras (stock/crypto)
  String? symbol;
  double? units;
  double? lastPrice;
  DateTime? priceUpdatedAt;

  Account({
    required this.id,
    required this.name,
    required this.kind,
    required this.currency,
    this.openingBalance = 0,
    this.group,
    this.icon = 'wallet',
    this.color = '#4F8EF7',
    this.includeInNetBalance = true,
    this.archived = false,
    this.sortOrder = 0,
    this.notes,
    List<String>? photoUris,
    this.qrImageUri,
    List<BalanceHistoryEntry>? balanceHistory,
    this.maintainingBalance,
    this.interestRate,
    this.interestFrequency,
    this.withholdingTaxOnInterest,
    this.creditLimit,
    this.statementDay,
    this.paymentDueDay,
    this.showUsedCreditInWallet = true,
    this.includeCreditDebtInNetWorth = true,
    this.principal,
    this.loanInterestRate,
    this.loanInterestType,
    this.loanPaymentAmount,
    this.loanTermMonths,
    this.loanStartDate,
    this.loanDueDay,
    this.loanPaymentsCountAsExpense = true,
    this.loanArchivedComplete = false,
    this.assetValue,
    this.annualAppreciationRate,
    this.symbol,
    this.units,
    this.lastPrice,
    this.priceUpdatedAt,
  })  : photoUris = photoUris ?? [],
        balanceHistory = balanceHistory ?? [];

  bool get isCreditCard => kind == AccountKind.creditCard;
  bool get isLoan => kind == AccountKind.loan;
  bool get isInvestment =>
      kind == AccountKind.usStock ||
      kind == AccountKind.phStock ||
      kind == AccountKind.crypto;
  bool get isAsset => kind == AccountKind.asset;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'kind': kind.name,
        'currency': currency,
        'openingBalance': openingBalance,
        'group': group,
        'icon': icon,
        'color': color,
        'includeInNetBalance': includeInNetBalance,
        'archived': archived,
        'sortOrder': sortOrder,
        'notes': notes,
        'photoUris': photoUris,
        'qrImageUri': qrImageUri,
        'balanceHistory': balanceHistory.map((e) => e.toJson()).toList(),
        'maintainingBalance': maintainingBalance,
        'interestRate': interestRate,
        'interestFrequency': interestFrequency,
        'withholdingTaxOnInterest': withholdingTaxOnInterest,
        'creditLimit': creditLimit,
        'statementDay': statementDay,
        'paymentDueDay': paymentDueDay,
        'showUsedCreditInWallet': showUsedCreditInWallet,
        'includeCreditDebtInNetWorth': includeCreditDebtInNetWorth,
        'principal': principal,
        'loanInterestRate': loanInterestRate,
        'loanInterestType': loanInterestType?.name,
        'loanPaymentAmount': loanPaymentAmount,
        'loanTermMonths': loanTermMonths,
        'loanStartDate': loanStartDate?.toIso8601String(),
        'loanDueDay': loanDueDay,
        'loanPaymentsCountAsExpense': loanPaymentsCountAsExpense,
        'loanArchivedComplete': loanArchivedComplete,
        'assetValue': assetValue,
        'annualAppreciationRate': annualAppreciationRate,
        'symbol': symbol,
        'units': units,
        'lastPrice': lastPrice,
        'priceUpdatedAt': priceUpdatedAt?.toIso8601String(),
      };

  factory Account.fromJson(Map<String, dynamic> j) => Account(
        id: j['id'],
        name: j['name'],
        kind: AccountKind.values.byName(j['kind']),
        currency: j['currency'],
        openingBalance: (j['openingBalance'] as num?)?.toDouble() ?? 0,
        group: j['group'],
        icon: j['icon'] ?? 'wallet',
        color: j['color'] ?? '#4F8EF7',
        includeInNetBalance: j['includeInNetBalance'] ?? true,
        archived: j['archived'] ?? false,
        sortOrder: j['sortOrder'] ?? 0,
        notes: j['notes'],
        photoUris: (j['photoUris'] as List?)?.cast<String>() ?? [],
        qrImageUri: j['qrImageUri'],
        balanceHistory: (j['balanceHistory'] as List?)
                ?.map((e) => BalanceHistoryEntry.fromJson(e))
                .toList() ??
            [],
        maintainingBalance: (j['maintainingBalance'] as num?)?.toDouble(),
        interestRate: (j['interestRate'] as num?)?.toDouble(),
        interestFrequency: j['interestFrequency'],
        withholdingTaxOnInterest: j['withholdingTaxOnInterest'],
        creditLimit: (j['creditLimit'] as num?)?.toDouble(),
        statementDay: j['statementDay'],
        paymentDueDay: j['paymentDueDay'],
        showUsedCreditInWallet: j['showUsedCreditInWallet'] ?? true,
        includeCreditDebtInNetWorth: j['includeCreditDebtInNetWorth'] ?? true,
        principal: (j['principal'] as num?)?.toDouble(),
        loanInterestRate: (j['loanInterestRate'] as num?)?.toDouble(),
        loanInterestType: j['loanInterestType'] != null
            ? InterestType.values.byName(j['loanInterestType'])
            : null,
        loanPaymentAmount: (j['loanPaymentAmount'] as num?)?.toDouble(),
        loanTermMonths: j['loanTermMonths'],
        loanStartDate: j['loanStartDate'] != null
            ? DateTime.parse(j['loanStartDate'])
            : null,
        loanDueDay: j['loanDueDay'],
        loanPaymentsCountAsExpense: j['loanPaymentsCountAsExpense'] ?? true,
        loanArchivedComplete: j['loanArchivedComplete'] ?? false,
        assetValue: (j['assetValue'] as num?)?.toDouble(),
        annualAppreciationRate:
            (j['annualAppreciationRate'] as num?)?.toDouble(),
        symbol: j['symbol'],
        units: (j['units'] as num?)?.toDouble(),
        lastPrice: (j['lastPrice'] as num?)?.toDouble(),
        priceUpdatedAt: j['priceUpdatedAt'] != null
            ? DateTime.parse(j['priceUpdatedAt'])
            : null,
      );
}
