import 'enums.dart';

class SubBudgetAllocation {
  final String subcategoryId;
  double amount;

  SubBudgetAllocation({required this.subcategoryId, required this.amount});

  Map<String, dynamic> toJson() => {
        'subcategoryId': subcategoryId,
        'amount': amount,
      };

  factory SubBudgetAllocation.fromJson(Map<String, dynamic> j) =>
      SubBudgetAllocation(
        subcategoryId: j['subcategoryId'],
        amount: (j['amount'] as num).toDouble(),
      );
}

class Budget {
  final String id;
  String categoryId;
  BudgetPeriod period;
  BudgetAmountType amountType;
  double amount; // fixed amount, or percent (0-100) if percentOfIncome
  bool rollover;
  int? biweeklyStartDay; // day of month anchor for custom biweekly window
  int? monthlyStartDay; // custom cycle start day, e.g. salary cutoff
  List<SubBudgetAllocation> subAllocations;
  bool archived;

  Budget({
    required this.id,
    required this.categoryId,
    required this.period,
    required this.amountType,
    required this.amount,
    this.rollover = false,
    this.biweeklyStartDay,
    this.monthlyStartDay,
    List<SubBudgetAllocation>? subAllocations,
    this.archived = false,
  }) : subAllocations = subAllocations ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'categoryId': categoryId,
        'period': period.name,
        'amountType': amountType.name,
        'amount': amount,
        'rollover': rollover,
        'biweeklyStartDay': biweeklyStartDay,
        'monthlyStartDay': monthlyStartDay,
        'subAllocations': subAllocations.map((e) => e.toJson()).toList(),
        'archived': archived,
      };

  factory Budget.fromJson(Map<String, dynamic> j) => Budget(
        id: j['id'],
        categoryId: j['categoryId'],
        period: BudgetPeriod.values.byName(j['period']),
        amountType: BudgetAmountType.values.byName(j['amountType']),
        amount: (j['amount'] as num).toDouble(),
        rollover: j['rollover'] ?? false,
        biweeklyStartDay: j['biweeklyStartDay'],
        monthlyStartDay: j['monthlyStartDay'],
        subAllocations: (j['subAllocations'] as List?)
                ?.map((e) => SubBudgetAllocation.fromJson(e))
                .toList() ??
            [],
        archived: j['archived'] ?? false,
      );
}
