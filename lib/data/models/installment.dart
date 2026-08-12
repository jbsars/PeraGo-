class InstallmentPayment {
  final String id;
  int installmentNumber;
  DateTime dueDate;
  double amount;
  bool paid;
  DateTime? paidDate;
  String? paidTxId;
  String? paidFromAccountId;

  InstallmentPayment({
    required this.id,
    required this.installmentNumber,
    required this.dueDate,
    required this.amount,
    this.paid = false,
    this.paidDate,
    this.paidTxId,
    this.paidFromAccountId,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'installmentNumber': installmentNumber,
        'dueDate': dueDate.toIso8601String(),
        'amount': amount,
        'paid': paid,
        'paidDate': paidDate?.toIso8601String(),
        'paidTxId': paidTxId,
        'paidFromAccountId': paidFromAccountId,
      };

  factory InstallmentPayment.fromJson(Map<String, dynamic> j) =>
      InstallmentPayment(
        id: j['id'],
        installmentNumber: j['installmentNumber'],
        dueDate: DateTime.parse(j['dueDate']),
        amount: (j['amount'] as num).toDouble(),
        paid: j['paid'] ?? false,
        paidDate:
            j['paidDate'] != null ? DateTime.parse(j['paidDate']) : null,
        paidTxId: j['paidTxId'],
        paidFromAccountId: j['paidFromAccountId'],
      );
}

class InstallmentPlan {
  final String id;
  String cardAccountId;
  String title;
  double total;
  double downPayment;
  int numberOfInstallments;
  double monthlyPayment;
  DateTime purchaseDate;
  DateTime firstDueDate;
  bool countsTowardSpending;
  List<String> tags;
  List<InstallmentPayment> payments;
  bool archived;

  InstallmentPlan({
    required this.id,
    required this.cardAccountId,
    required this.title,
    required this.total,
    this.downPayment = 0,
    required this.numberOfInstallments,
    required this.monthlyPayment,
    required this.purchaseDate,
    required this.firstDueDate,
    this.countsTowardSpending = true,
    List<String>? tags,
    List<InstallmentPayment>? payments,
    this.archived = false,
  })  : tags = tags ?? [],
        payments = payments ?? [];

  double get financedAmount => total - downPayment;
  double get amountPaid =>
      payments.where((p) => p.paid).fold(0.0, (s, p) => s + p.amount);
  double get remainingBalance => financedAmount - amountPaid;
  DateTime get finalDueDate =>
      payments.isEmpty ? firstDueDate : payments.last.dueDate;
  InstallmentPayment? get nextDue {
    final upcoming = payments.where((p) => !p.paid).toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return upcoming.isEmpty ? null : upcoming.first;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'cardAccountId': cardAccountId,
        'title': title,
        'total': total,
        'downPayment': downPayment,
        'numberOfInstallments': numberOfInstallments,
        'monthlyPayment': monthlyPayment,
        'purchaseDate': purchaseDate.toIso8601String(),
        'firstDueDate': firstDueDate.toIso8601String(),
        'countsTowardSpending': countsTowardSpending,
        'tags': tags,
        'payments': payments.map((e) => e.toJson()).toList(),
        'archived': archived,
      };

  factory InstallmentPlan.fromJson(Map<String, dynamic> j) => InstallmentPlan(
        id: j['id'],
        cardAccountId: j['cardAccountId'],
        title: j['title'],
        total: (j['total'] as num).toDouble(),
        downPayment: (j['downPayment'] as num?)?.toDouble() ?? 0,
        numberOfInstallments: j['numberOfInstallments'],
        monthlyPayment: (j['monthlyPayment'] as num).toDouble(),
        purchaseDate: DateTime.parse(j['purchaseDate']),
        firstDueDate: DateTime.parse(j['firstDueDate']),
        countsTowardSpending: j['countsTowardSpending'] ?? true,
        tags: (j['tags'] as List?)?.cast<String>() ?? [],
        payments: (j['payments'] as List?)
                ?.map((e) => InstallmentPayment.fromJson(e))
                .toList() ??
            [],
        archived: j['archived'] ?? false,
      );
}
