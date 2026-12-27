class ProtectedFundModel {
  const ProtectedFundModel({
    required this.id,
    required this.name,
    required this.minAmount,
    this.colorHex = '#280155',
    this.iconKey = 'shield',
    this.note = '',
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final int minAmount;
  final String colorHex;
  final String iconKey;
  final String note;
  final bool isActive;
  final String createdAt;
  final String updatedAt;

  ProtectedFundModel copyWith({
    String? name,
    int? minAmount,
    String? colorHex,
    String? iconKey,
    String? note,
    bool? isActive,
    String? updatedAt,
  }) {
    return ProtectedFundModel(
      id: id,
      name: name ?? this.name,
      minAmount: minAmount ?? this.minAmount,
      colorHex: colorHex ?? this.colorHex,
      iconKey: iconKey ?? this.iconKey,
      note: note ?? this.note,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'min_amount': minAmount,
        'color_hex': colorHex,
        'icon_key': iconKey,
        'note': note,
        'is_active': isActive ? 1 : 0,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  factory ProtectedFundModel.fromMap(Map<String, Object?> map) {
    return ProtectedFundModel(
      id: map['id'] as String,
      name: map['name'] as String,
      minAmount: (map['min_amount'] as int?) ?? 0,
      colorHex: (map['color_hex'] as String?) ?? '#280155',
      iconKey: (map['icon_key'] as String?) ?? 'shield',
      note: (map['note'] as String?) ?? '',
      isActive: ((map['is_active'] as int?) ?? 1) == 1,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }
}
