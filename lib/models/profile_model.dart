class ProfileModel {
  const ProfileModel({
    required this.name,
    required this.openingBalance,
    required this.avatarColor,
    required this.onboardingDone,
    required this.updatedAt,
  });

  final String name;
  final int openingBalance;
  final String avatarColor;
  final bool onboardingDone;
  final String updatedAt;

  ProfileModel copyWith({
    String? name,
    int? openingBalance,
    String? avatarColor,
    bool? onboardingDone,
    String? updatedAt,
  }) {
    return ProfileModel(
      name: name ?? this.name,
      openingBalance: openingBalance ?? this.openingBalance,
      avatarColor: avatarColor ?? this.avatarColor,
      onboardingDone: onboardingDone ?? this.onboardingDone,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() => {
        'id': 1,
        'name': name,
        'opening_balance': openingBalance,
        'avatar_color': avatarColor,
        'onboarding_done': onboardingDone ? 1 : 0,
        'updated_at': updatedAt,
      };

  factory ProfileModel.fromMap(Map<String, Object?> map) {
    return ProfileModel(
      name: (map['name'] as String?) ?? 'Saya',
      openingBalance: (map['opening_balance'] as int?) ?? 0,
      avatarColor: (map['avatar_color'] as String?) ?? '#280155',
      onboardingDone: ((map['onboarding_done'] as int?) ?? 0) == 1,
      updatedAt: (map['updated_at'] as String?) ?? DateTime.now().toIso8601String(),
    );
  }
}
