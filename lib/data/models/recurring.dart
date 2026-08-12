import 'enums.dart';

class RecurringSchedule {
  final String id;
  RecurrenceKind kind;
  RecurrenceFrequency frequency;
  String name;
  double amount;
  String currency;
  String? accountId;
  String? categoryId;
  String? subcategoryId;
  String? note;
  List<String> tags;

  DateTime startDate;
  DateTime? stopDate;
  int? stopAfterCount;
  double? stopAfterTotalAmount;

  // twice-monthly specific
  int? dayOne;
  int? dayTwo;

  bool autoProcess; // else manual confirmation
  DateTime? nextDueDate;
  int occurrencesCreated;
  double totalAmountCreated;
  bool active;
  List<String> createdTxIds;

  RecurringSchedule({
    required this.id,
    required this.kind,
    required this.frequency,
    required this.name,
    required this.amount,
    required this.currency,
    this.accountId,
    this.categoryId,
    this.subcategoryId,
    this.note,
    List<String>? tags,
    required this.startDate,
    this.stopDate,
    this.stopAfterCount,
    this.stopAfterTotalAmount,
    this.dayOne,
    this.dayTwo,
    this.autoProcess = true,
    this.nextDueDate,
    this.occurrencesCreated = 0,
    this.totalAmountCreated = 0,
    this.active = true,
    List<String>? createdTxIds,
  })  : tags = tags ?? [],
        createdTxIds = createdTxIds ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind.name,
        'frequency': frequency.name,
        'name': name,
        'amount': amount,
        'currency': currency,
        'accountId': accountId,
        'categoryId': categoryId,
        'subcategoryId': subcategoryId,
        'note': note,
        'tags': tags,
        'startDate': startDate.toIso8601String(),
        'stopDate': stopDate?.toIso8601String(),
        'stopAfterCount': stopAfterCount,
        'stopAfterTotalAmount': stopAfterTotalAmount,
        'dayOne': dayOne,
        'dayTwo': dayTwo,
        'autoProcess': autoProcess,
        'nextDueDate': nextDueDate?.toIso8601String(),
        'occurrencesCreated': occurrencesCreated,
        'totalAmountCreated': totalAmountCreated,
        'active': active,
        'createdTxIds': createdTxIds,
      };

  factory RecurringSchedule.fromJson(Map<String, dynamic> j) =>
      RecurringSchedule(
        id: j['id'],
        kind: RecurrenceKind.values.byName(j['kind']),
        frequency: RecurrenceFrequency.values.byName(j['frequency']),
        name: j['name'],
        amount: (j['amount'] as num).toDouble(),
        currency: j['currency'],
        accountId: j['accountId'],
        categoryId: j['categoryId'],
        subcategoryId: j['subcategoryId'],
        note: j['note'],
        tags: (j['tags'] as List?)?.cast<String>() ?? [],
        startDate: DateTime.parse(j['startDate']),
        stopDate:
            j['stopDate'] != null ? DateTime.parse(j['stopDate']) : null,
        stopAfterCount: j['stopAfterCount'],
        stopAfterTotalAmount:
            (j['stopAfterTotalAmount'] as num?)?.toDouble(),
        dayOne: j['dayOne'],
        dayTwo: j['dayTwo'],
        autoProcess: j['autoProcess'] ?? true,
        nextDueDate: j['nextDueDate'] != null
            ? DateTime.parse(j['nextDueDate'])
            : null,
        occurrencesCreated: j['occurrencesCreated'] ?? 0,
        totalAmountCreated:
            (j['totalAmountCreated'] as num?)?.toDouble() ?? 0,
        active: j['active'] ?? true,
        createdTxIds: (j['createdTxIds'] as List?)?.cast<String>() ?? [],
      );
}

class PlannedItem {
  final String id;
  RecurrenceKind kind; // expense or income (one-time)
  String name;
  double amount;
  String currency;
  String? accountId;
  String? categoryId;
  String? subcategoryId;
  DateTime date;
  String? note;
  List<String> tags;
  bool logged;
  String? loggedTxId;

  PlannedItem({
    required this.id,
    required this.kind,
    required this.name,
    required this.amount,
    required this.currency,
    this.accountId,
    this.categoryId,
    this.subcategoryId,
    required this.date,
    this.note,
    List<String>? tags,
    this.logged = false,
    this.loggedTxId,
  }) : tags = tags ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind.name,
        'name': name,
        'amount': amount,
        'currency': currency,
        'accountId': accountId,
        'categoryId': categoryId,
        'subcategoryId': subcategoryId,
        'date': date.toIso8601String(),
        'note': note,
        'tags': tags,
        'logged': logged,
        'loggedTxId': loggedTxId,
      };

  factory PlannedItem.fromJson(Map<String, dynamic> j) => PlannedItem(
        id: j['id'],
        kind: RecurrenceKind.values.byName(j['kind']),
        name: j['name'],
        amount: (j['amount'] as num).toDouble(),
        currency: j['currency'],
        accountId: j['accountId'],
        categoryId: j['categoryId'],
        subcategoryId: j['subcategoryId'],
        date: DateTime.parse(j['date']),
        note: j['note'],
        tags: (j['tags'] as List?)?.cast<String>() ?? [],
        logged: j['logged'] ?? false,
        loggedTxId: j['loggedTxId'],
      );
}
