import '../core/enums.dart';

class WishlistModel {
  const WishlistModel({
    required this.id,
    required this.title,
    required this.targetAmount,
    this.savedAmount = 0,
    this.priority = WishlistPriority.medium,
    this.targetDate,
    this.iconKey = 'star',
    this.colorHex = '#280155',
    this.note = '',
    this.isAchieved = false,
    this.achievedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final int targetAmount;
  final int savedAmount;
  final WishlistPriority priority;
  final String? targetDate;
  final String iconKey;
  final String colorHex;
  final String note;
  final bool isAchieved;
  final String? achievedAt;
  final String createdAt;
  final String updatedAt;

  double get progress =>
      targetAmount <= 0 ? 0 : (savedAmount / targetAmount).clamp(0.0, 1.0);

  int get remaining => (targetAmount - savedAmount).clamp(0, targetAmount);

  WishlistModel copyWith({
    String? title,
    int? targetAmount,
    int? savedAmount,
    WishlistPriority? priority,
    String? targetDate,
    bool clearTargetDate = false,
    String? iconKey,
    String? colorHex,
    String? note,
    bool? isAchieved,
    String? achievedAt,
    bool clearAchievedAt = false,
    String? updatedAt,
  }) {
    return WishlistModel(
      id: id,
      title: title ?? this.title,
      targetAmount: targetAmount ?? this.targetAmount,
      savedAmount: savedAmount ?? this.savedAmount,
      priority: priority ?? this.priority,
      targetDate: clearTargetDate ? null : (targetDate ?? this.targetDate),
      iconKey: iconKey ?? this.iconKey,
      colorHex: colorHex ?? this.colorHex,
      note: note ?? this.note,
      isAchieved: isAchieved ?? this.isAchieved,
      achievedAt: clearAchievedAt ? null : (achievedAt ?? this.achievedAt),
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'target_amount': targetAmount,
        'saved_amount': savedAmount,
        'priority': priority.value,
        'target_date': targetDate,
        'icon_key': iconKey,
        'color_hex': colorHex,
        'note': note,
        'is_achieved': isAchieved ? 1 : 0,
        'achieved_at': achievedAt,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  factory WishlistModel.fromMap(Map<String, Object?> map) {
    return WishlistModel(
      id: map['id'] as String,
      title: map['title'] as String,
      targetAmount: map['target_amount'] as int,
      savedAmount: (map['saved_amount'] as int?) ?? 0,
      priority: WishlistPriority.fromValue((map['priority'] as int?) ?? 2),
      targetDate: map['target_date'] as String?,
      iconKey: (map['icon_key'] as String?) ?? 'star',
      colorHex: (map['color_hex'] as String?) ?? '#280155',
      note: (map['note'] as String?) ?? '',
      isAchieved: ((map['is_achieved'] as int?) ?? 0) == 1,
      achievedAt: map['achieved_at'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }
}
