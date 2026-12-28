class ProfileModel {
  const ProfileModel({
    required this.name,
    required this.openingSavingsBalance,
    required this.openingDailyBalance,
    required this.avatarColor,
    required this.onboardingDone,
    this.maskSavingsBalance = true,
    this.maskDailyBalance = true,
    required this.updatedAt,
  });

  final String name;
  final int openingSavingsBalance;
  final int openingDailyBalance;
  final String avatarColor;
  final bool onboardingDone;
  final bool maskSavingsBalance;
  final bool maskDailyBalance;
  final String updatedAt;

  ProfileModel copyWith({
    String? name,
    int? openingSavingsBalance,
    int? openingDailyBalance,
    String? avatarColor,
    bool? onboardingDone,
    bool? maskSavingsBalance,
    bool? maskDailyBalance,
    String? updatedAt,
  }) {
    return ProfileModel(
      name: name ?? this.name,
      openingSavingsBalance:
          openingSavingsBalance ?? this.openingSavingsBalance,
      openingDailyBalance: openingDailyBalance ?? this.openingDailyBalance,
      avatarColor: avatarColor ?? this.avatarColor,
      onboardingDone: onboardingDone ?? this.onboardingDone,
      maskSavingsBalance: maskSavingsBalance ?? this.maskSavingsBalance,
      maskDailyBalance: maskDailyBalance ?? this.maskDailyBalance,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() => {
        'id': 1,
        'name': name,
        'opening_savings_balance': openingSavingsBalance,
        'opening_daily_balance': openingDailyBalance,
        'avatar_color': avatarColor,
        'onboarding_done': onboardingDone ? 1 : 0,
        'mask_savings_balance': maskSavingsBalance ? 1 : 0,
        'mask_daily_balance': maskDailyBalance ? 1 : 0,
        'updated_at': updatedAt,
      };

  factory ProfileModel.fromMap(Map<String, Object?> map) {
    return ProfileModel(
      name: (map['name'] as String?) ?? 'Saya',
      openingSavingsBalance: (map['opening_savings_balance'] as int?) ?? 0,
      openingDailyBalance: (map['opening_daily_balance'] as int?) ??
          (map['opening_balance'] as int?) ??
          0,
      avatarColor: (map['avatar_color'] as String?) ?? '#280155',
      onboardingDone: ((map['onboarding_done'] as int?) ?? 0) == 1,
      maskSavingsBalance: ((map['mask_savings_balance'] as int?) ?? 1) == 1,
      maskDailyBalance: ((map['mask_daily_balance'] as int?) ?? 1) == 1,
      updatedAt:
          (map['updated_at'] as String?) ?? DateTime.now().toIso8601String(),
    );
  }
}
