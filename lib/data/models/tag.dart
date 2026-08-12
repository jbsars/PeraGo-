class Tag {
  final String id;
  String name;
  String color;
  bool archived;
  int sortOrder;

  Tag({
    required this.id,
    required this.name,
    this.color = '#4F8EF7',
    this.archived = false,
    this.sortOrder = 0,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'color': color,
        'archived': archived,
        'sortOrder': sortOrder,
      };

  factory Tag.fromJson(Map<String, dynamic> j) => Tag(
        id: j['id'],
        name: j['name'],
        color: j['color'] ?? '#4F8EF7',
        archived: j['archived'] ?? false,
        sortOrder: j['sortOrder'] ?? 0,
      );
}

class Contact {
  final String id;
  String name;
  String? notes;
  String? photoUri;
  bool archived;

  Contact({
    required this.id,
    required this.name,
    this.notes,
    this.photoUri,
    this.archived = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'notes': notes,
        'photoUri': photoUri,
        'archived': archived,
      };

  factory Contact.fromJson(Map<String, dynamic> j) => Contact(
        id: j['id'],
        name: j['name'],
        notes: j['notes'],
        photoUri: j['photoUri'],
        archived: j['archived'] ?? false,
      );
}

class Trip {
  final String id;
  String name;
  String icon;
  DateTime startDate;
  DateTime? endDate;
  bool active;
  String tagId;

  Trip({
    required this.id,
    required this.name,
    this.icon = 'flight',
    required this.startDate,
    this.endDate,
    this.active = true,
    required this.tagId,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'icon': icon,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate?.toIso8601String(),
        'active': active,
        'tagId': tagId,
      };

  factory Trip.fromJson(Map<String, dynamic> j) => Trip(
        id: j['id'],
        name: j['name'],
        icon: j['icon'] ?? 'flight',
        startDate: DateTime.parse(j['startDate']),
        endDate: j['endDate'] != null ? DateTime.parse(j['endDate']) : null,
        active: j['active'] ?? true,
        tagId: j['tagId'],
      );
}
