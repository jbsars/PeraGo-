enum NoteKind { expense, shopping, reminder }

class AppNote {
  final String id;
  NoteKind kind;
  String title;
  String? details;
  DateTime? dueDate;
  bool complete;
  DateTime createdAt;

  AppNote({
    required this.id,
    required this.kind,
    required this.title,
    this.details,
    this.dueDate,
    this.complete = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind.name,
        'title': title,
        'details': details,
        'dueDate': dueDate?.toIso8601String(),
        'complete': complete,
        'createdAt': createdAt.toIso8601String(),
      };

  factory AppNote.fromJson(Map<String, dynamic> j) => AppNote(
        id: j['id'],
        kind: NoteKind.values.byName(j['kind']),
        title: j['title'],
        details: j['details'],
        dueDate: j['dueDate'] != null ? DateTime.parse(j['dueDate']) : null,
        complete: j['complete'] ?? false,
        createdAt: j['createdAt'] != null
            ? DateTime.parse(j['createdAt'])
            : DateTime.now(),
      );
}

class ShoppingItem {
  final String id;
  String name;
  double quantity;
  double unitPrice;
  bool complete;

  ShoppingItem({
    required this.id,
    required this.name,
    this.quantity = 1,
    this.unitPrice = 0,
    this.complete = false,
  });

  double get total => quantity * unitPrice;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'quantity': quantity,
        'unitPrice': unitPrice,
        'complete': complete,
      };

  factory ShoppingItem.fromJson(Map<String, dynamic> j) => ShoppingItem(
        id: j['id'],
        name: j['name'],
        quantity: (j['quantity'] as num?)?.toDouble() ?? 1,
        unitPrice: (j['unitPrice'] as num?)?.toDouble() ?? 0,
        complete: j['complete'] ?? false,
      );
}

class ShoppingListModel {
  final String id;
  String name;
  List<ShoppingItem> items;
  DateTime createdAt;

  ShoppingListModel({
    required this.id,
    required this.name,
    List<ShoppingItem>? items,
    DateTime? createdAt,
  })  : items = items ?? [],
        createdAt = createdAt ?? DateTime.now();

  double get estimatedTotal => items.fold(0.0, (s, i) => s + i.total);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'items': items.map((e) => e.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory ShoppingListModel.fromJson(Map<String, dynamic> j) =>
      ShoppingListModel(
        id: j['id'],
        name: j['name'],
        items: (j['items'] as List?)
                ?.map((e) => ShoppingItem.fromJson(e))
                .toList() ??
            [],
        createdAt: j['createdAt'] != null
            ? DateTime.parse(j['createdAt'])
            : DateTime.now(),
      );
}

class Warranty {
  final String id;
  String itemName;
  String? seller;
  DateTime purchaseDate;
  DateTime warrantyEndDate;
  String? notes;
  String? imageUri;

  Warranty({
    required this.id,
    required this.itemName,
    this.seller,
    required this.purchaseDate,
    required this.warrantyEndDate,
    this.notes,
    this.imageUri,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'itemName': itemName,
        'seller': seller,
        'purchaseDate': purchaseDate.toIso8601String(),
        'warrantyEndDate': warrantyEndDate.toIso8601String(),
        'notes': notes,
        'imageUri': imageUri,
      };

  factory Warranty.fromJson(Map<String, dynamic> j) => Warranty(
        id: j['id'],
        itemName: j['itemName'],
        seller: j['seller'],
        purchaseDate: DateTime.parse(j['purchaseDate']),
        warrantyEndDate: DateTime.parse(j['warrantyEndDate']),
        notes: j['notes'],
        imageUri: j['imageUri'],
      );
}
