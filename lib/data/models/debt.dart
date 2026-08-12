import 'enums.dart';

class DebtEntry {
  // Represents either a borrowing (adds to principal) or a payment
  // (reduces balance), for both Debt and Receivable.
  final String id;
  bool isBorrowingOrAdvance; // true = increases amount owed
  DateTime date;
  double amount;
  String? accountId; // where money went / came from
  double? fee;
  String? description;
  List<String> imageUris;
  List<String> tags;
  String? txId;
  bool isOffset;
  String? offsetWithId; // id of the other debt/receivable offset against

  DebtEntry({
    required this.id,
    required this.isBorrowingOrAdvance,
    required this.date,
    required this.amount,
    this.accountId,
    this.fee,
    this.description,
    List<String>? imageUris,
    List<String>? tags,
    this.txId,
    this.isOffset = false,
    this.offsetWithId,
  })  : imageUris = imageUris ?? [],
        tags = tags ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'isBorrowingOrAdvance': isBorrowingOrAdvance,
        'date': date.toIso8601String(),
        'amount': amount,
        'accountId': accountId,
        'fee': fee,
        'description': description,
        'imageUris': imageUris,
        'tags': tags,
        'txId': txId,
        'isOffset': isOffset,
        'offsetWithId': offsetWithId,
      };

  factory DebtEntry.fromJson(Map<String, dynamic> j) => DebtEntry(
        id: j['id'],
        isBorrowingOrAdvance: j['isBorrowingOrAdvance'] ?? false,
        date: DateTime.parse(j['date']),
        amount: (j['amount'] as num).toDouble(),
        accountId: j['accountId'],
        fee: (j['fee'] as num?)?.toDouble(),
        description: j['description'],
        imageUris: (j['imageUris'] as List?)?.cast<String>() ?? [],
        tags: (j['tags'] as List?)?.cast<String>() ?? [],
        txId: j['txId'],
        isOffset: j['isOffset'] ?? false,
        offsetWithId: j['offsetWithId'],
      );
}

/// Covers both money-you-owe (Debt) and money-owed-to-you (Receivable).
class DebtRecord {
  final String id;
  DebtDirection direction;
  String personName;
  String currency;
  double originalAmount;
  DateTime? dueDate;
  String? notes;
  bool closed;

  // Recurring payment schedule (debts)
  RecurrenceFrequency? recurrenceFrequency;
  String? linkedAccountId;

  // Receivable interest
  ReceivableInterestType interestType;
  double? interestRate;
  int? interestTermMonths;

  List<DebtEntry> entries;

  DebtRecord({
    required this.id,
    required this.direction,
    required this.personName,
    required this.currency,
    required this.originalAmount,
    this.dueDate,
    this.notes,
    this.closed = false,
    this.recurrenceFrequency,
    this.linkedAccountId,
    this.interestType = ReceivableInterestType.none,
    this.interestRate,
    this.interestTermMonths,
    List<DebtEntry>? entries,
  }) : entries = entries ?? [];

  double get totalBorrowedOrAdvanced =>
      originalAmount +
      entries
          .where((e) => e.isBorrowingOrAdvance)
          .fold(0.0, (s, e) => s + e.amount);

  double get totalPaidOrCollected => entries
      .where((e) => !e.isBorrowingOrAdvance)
      .fold(0.0, (s, e) => s + e.amount);

  double get interestAmount {
    if (direction != DebtDirection.receivable) return 0;
    if (interestType == ReceivableInterestType.none || interestRate == null) {
      return 0;
    }
    if (interestType == ReceivableInterestType.oneTime) {
      return originalAmount * (interestRate! / 100);
    }
    // monthly simple interest over term
    final months = interestTermMonths ?? 1;
    return originalAmount * (interestRate! / 100) * months;
  }

  double get totalToCollect => totalBorrowedOrAdvanced + interestAmount;

  double get outstandingBalance {
    final total =
        direction == DebtDirection.receivable ? totalToCollect : totalBorrowedOrAdvanced;
    return (total - totalPaidOrCollected).clamp(0, double.infinity);
  }

  double get progress {
    final total =
        direction == DebtDirection.receivable ? totalToCollect : totalBorrowedOrAdvanced;
    if (total <= 0) return 1;
    return (totalPaidOrCollected / total).clamp(0, 1);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'direction': direction.name,
        'personName': personName,
        'currency': currency,
        'originalAmount': originalAmount,
        'dueDate': dueDate?.toIso8601String(),
        'notes': notes,
        'closed': closed,
        'recurrenceFrequency': recurrenceFrequency?.name,
        'linkedAccountId': linkedAccountId,
        'interestType': interestType.name,
        'interestRate': interestRate,
        'interestTermMonths': interestTermMonths,
        'entries': entries.map((e) => e.toJson()).toList(),
      };

  factory DebtRecord.fromJson(Map<String, dynamic> j) => DebtRecord(
        id: j['id'],
        direction: DebtDirection.values.byName(j['direction']),
        personName: j['personName'],
        currency: j['currency'],
        originalAmount: (j['originalAmount'] as num).toDouble(),
        dueDate: j['dueDate'] != null ? DateTime.parse(j['dueDate']) : null,
        notes: j['notes'],
        closed: j['closed'] ?? false,
        recurrenceFrequency: j['recurrenceFrequency'] != null
            ? RecurrenceFrequency.values.byName(j['recurrenceFrequency'])
            : null,
        linkedAccountId: j['linkedAccountId'],
        interestType: j['interestType'] != null
            ? ReceivableInterestType.values.byName(j['interestType'])
            : ReceivableInterestType.none,
        interestRate: (j['interestRate'] as num?)?.toDouble(),
        interestTermMonths: j['interestTermMonths'],
        entries: (j['entries'] as List?)
                ?.map((e) => DebtEntry.fromJson(e))
                .toList() ??
            [],
      );
}
