import '../core/enums.dart';

class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    required this.type,
    required this.iconKey,
    required this.colorHex,
    this.isDefault = false,
    this.isArchived = false,
    this.sortOrder = 0,
    required this.createdAt,
  });

  final String id;
  final String name;
  final TransactionType type;
  final String iconKey;
  final String colorHex;
  final bool isDefault;
  final bool isArchived;
  final int sortOrder;
  final String createdAt;

  CategoryModel copyWith({
    String? name,
    String? iconKey,
    String? colorHex,
    bool? isArchived,
    int? sortOrder,
  }) {
    return CategoryModel(
      id: id,
      name: name ?? this.name,
      type: type,
      iconKey: iconKey ?? this.iconKey,
      colorHex: colorHex ?? this.colorHex,
      isDefault: isDefault,
      isArchived: isArchived ?? this.isArchived,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'type': type.dbValue,
        'icon_key': iconKey,
        'color_hex': colorHex,
        'is_default': isDefault ? 1 : 0,
        'is_archived': isArchived ? 1 : 0,
        'sort_order': sortOrder,
        'created_at': createdAt,
      };

  factory CategoryModel.fromMap(Map<String, Object?> map) {
    return CategoryModel(
      id: map['id'] as String,
      name: map['name'] as String,
      type: TransactionType.fromDb(map['type'] as String),
      iconKey: map['icon_key'] as String,
      colorHex: map['color_hex'] as String,
      isDefault: ((map['is_default'] as int?) ?? 0) == 1,
      isArchived: ((map['is_archived'] as int?) ?? 0) == 1,
      sortOrder: (map['sort_order'] as int?) ?? 0,
      createdAt: map['created_at'] as String,
    );
  }
}
