import 'enums.dart';

class SplitParticipant {
  final String id;
  String? contactId; // null = me
  double share;
  bool settled;
  DateTime? settledDate;

  SplitParticipant({
    required this.id,
    this.contactId,
    required this.share,
    this.settled = false,
    this.settledDate,
  });

  bool get isMe => contactId == null;

  Map<String, dynamic> toJson() => {
        'id': id,
        'contactId': contactId,
        'share': share,
        'settled': settled,
        'settledDate': settledDate?.toIso8601String(),
      };

  factory SplitParticipant.fromJson(Map<String, dynamic> j) =>
      SplitParticipant(
        id: j['id'],
        contactId: j['contactId'],
        share: (j['share'] as num).toDouble(),
        settled: j['settled'] ?? false,
        settledDate: j['settledDate'] != null
            ? DateTime.parse(j['settledDate'])
            : null,
      );
}

class SplitBill {
  final String id;
  String title;
  String? note;
  double totalAmount;
  String currency;
  DateTime date;
  SplitPaidBy paidBy;
  String? paidByContactId; // when paidBy == other
  String? categoryId;
  String? subcategoryId;
  String? linkedAccountId;
  String? linkedTxId;
  List<SplitParticipant> participants;
  List<String> tags;

  SplitBill({
    required this.id,
    required this.title,
    this.note,
    required this.totalAmount,
    required this.currency,
    required this.date,
    this.paidBy = SplitPaidBy.me,
    this.paidByContactId,
    this.categoryId,
    this.subcategoryId,
    this.linkedAccountId,
    this.linkedTxId,
    List<SplitParticipant>? participants,
    List<String>? tags,
  })  : participants = participants ?? [],
        tags = tags ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'note': note,
        'totalAmount': totalAmount,
        'currency': currency,
        'date': date.toIso8601String(),
        'paidBy': paidBy.name,
        'paidByContactId': paidByContactId,
        'categoryId': categoryId,
        'subcategoryId': subcategoryId,
        'linkedAccountId': linkedAccountId,
        'linkedTxId': linkedTxId,
        'participants': participants.map((e) => e.toJson()).toList(),
        'tags': tags,
      };

  factory SplitBill.fromJson(Map<String, dynamic> j) => SplitBill(
        id: j['id'],
        title: j['title'],
        note: j['note'],
        totalAmount: (j['totalAmount'] as num).toDouble(),
        currency: j['currency'],
        date: DateTime.parse(j['date']),
        paidBy: SplitPaidBy.values.byName(j['paidBy'] ?? 'me'),
        paidByContactId: j['paidByContactId'],
        categoryId: j['categoryId'],
        subcategoryId: j['subcategoryId'],
        linkedAccountId: j['linkedAccountId'],
        linkedTxId: j['linkedTxId'],
        participants: (j['participants'] as List?)
                ?.map((e) => SplitParticipant.fromJson(e))
                .toList() ??
            [],
        tags: (j['tags'] as List?)?.cast<String>() ?? [],
      );
}
