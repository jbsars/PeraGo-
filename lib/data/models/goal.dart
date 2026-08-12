class GoalMovement {
  final String id;
  DateTime date;
  double amount; // positive = deposit, negative = withdrawal
  String? fromAccountId; // deposit source / withdrawal destination
  String? note;
  List<String> tags;
  String? txId;

  GoalMovement({
    required this.id,
    required this.date,
    required this.amount,
    this.fromAccountId,
    this.note,
    List<String>? tags,
    this.txId,
  }) : tags = tags ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'amount': amount,
        'fromAccountId': fromAccountId,
        'note': note,
        'tags': tags,
        'txId': txId,
      };

  factory GoalMovement.fromJson(Map<String, dynamic> j) => GoalMovement(
        id: j['id'],
        date: DateTime.parse(j['date']),
        amount: (j['amount'] as num).toDouble(),
        fromAccountId: j['fromAccountId'],
        note: j['note'],
        tags: (j['tags'] as List?)?.cast<String>() ?? [],
        txId: j['txId'],
      );
}

class Goal {
  final String id;
  String name;
  String currency;
  double targetAmount;
  double startingAmount;
  DateTime? targetDate;
  String? imageUri;
  String? notes;
  String? linkedAccountId;
  bool featuredOnHome;
  bool showAdjustedBalanceInWallet;
  bool archived;
  List<GoalMovement> movements;

  Goal({
    required this.id,
    required this.name,
    required this.currency,
    required this.targetAmount,
    this.startingAmount = 0,
    this.targetDate,
    this.imageUri,
    this.notes,
    this.linkedAccountId,
    this.featuredOnHome = false,
    this.showAdjustedBalanceInWallet = false,
    this.archived = false,
    List<GoalMovement>? movements,
  }) : movements = movements ?? [];

  double get currentAmount =>
      startingAmount + movements.fold(0.0, (s, m) => s + m.amount);
  double get remaining => (targetAmount - currentAmount).clamp(0, double.infinity);
  double get progress =>
      targetAmount <= 0 ? 0 : (currentAmount / targetAmount).clamp(0, 1);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'currency': currency,
        'targetAmount': targetAmount,
        'startingAmount': startingAmount,
        'targetDate': targetDate?.toIso8601String(),
        'imageUri': imageUri,
        'notes': notes,
        'linkedAccountId': linkedAccountId,
        'featuredOnHome': featuredOnHome,
        'showAdjustedBalanceInWallet': showAdjustedBalanceInWallet,
        'archived': archived,
        'movements': movements.map((e) => e.toJson()).toList(),
      };

  factory Goal.fromJson(Map<String, dynamic> j) => Goal(
        id: j['id'],
        name: j['name'],
        currency: j['currency'],
        targetAmount: (j['targetAmount'] as num).toDouble(),
        startingAmount: (j['startingAmount'] as num?)?.toDouble() ?? 0,
        targetDate:
            j['targetDate'] != null ? DateTime.parse(j['targetDate']) : null,
        imageUri: j['imageUri'],
        notes: j['notes'],
        linkedAccountId: j['linkedAccountId'],
        featuredOnHome: j['featuredOnHome'] ?? false,
        showAdjustedBalanceInWallet:
            j['showAdjustedBalanceInWallet'] ?? false,
        archived: j['archived'] ?? false,
        movements: (j['movements'] as List?)
                ?.map((e) => GoalMovement.fromJson(e))
                .toList() ??
            [],
      );
}
