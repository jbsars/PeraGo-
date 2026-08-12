import 'enums.dart';

class Subcategory {
  final String id;
  String name;
  String icon;
  bool hidden;
  int sortOrder;

  Subcategory({
    required this.id,
    required this.name,
    this.icon = 'tag',
    this.hidden = false,
    this.sortOrder = 0,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'icon': icon,
        'hidden': hidden,
        'sortOrder': sortOrder,
      };

  factory Subcategory.fromJson(Map<String, dynamic> j) => Subcategory(
        id: j['id'],
        name: j['name'],
        icon: j['icon'] ?? 'tag',
        hidden: j['hidden'] ?? false,
        sortOrder: j['sortOrder'] ?? 0,
      );
}

class Category {
  final String id;
  String name;
  CategoryKind kind;
  String icon;
  String color;
  String? imageUri;
  bool builtIn;
  bool hidden;
  int sortOrder;
  List<Subcategory> subcategories;

  Category({
    required this.id,
    required this.name,
    required this.kind,
    this.icon = 'category',
    this.color = '#4F8EF7',
    this.imageUri,
    this.builtIn = false,
    this.hidden = false,
    this.sortOrder = 0,
    List<Subcategory>? subcategories,
  }) : subcategories = subcategories ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'kind': kind.name,
        'icon': icon,
        'color': color,
        'imageUri': imageUri,
        'builtIn': builtIn,
        'hidden': hidden,
        'sortOrder': sortOrder,
        'subcategories': subcategories.map((e) => e.toJson()).toList(),
      };

  factory Category.fromJson(Map<String, dynamic> j) => Category(
        id: j['id'],
        name: j['name'],
        kind: CategoryKind.values.byName(j['kind']),
        icon: j['icon'] ?? 'category',
        color: j['color'] ?? '#4F8EF7',
        imageUri: j['imageUri'],
        builtIn: j['builtIn'] ?? false,
        hidden: j['hidden'] ?? false,
        sortOrder: j['sortOrder'] ?? 0,
        subcategories: (j['subcategories'] as List?)
                ?.map((e) => Subcategory.fromJson(e))
                .toList() ??
            [],
      );
}
