class ProfileModel {
  const ProfileModel({
    required this.name,
    this.openingDanaSimpan = 0,
    this.openingDompetHarian = 0,
    this.hideDanaSimpan = true,
    this.hideDompetHarian = true,
    required this.avatarColor,
    required this.onboardingDone,
    required this.updatedAt,
  });

  final String name;

  /// Saldo awal Dana Simpan (pengeluaran besar / non-harian).
  final int openingDanaSimpan;

  /// Saldo awal Dompet Harian (makan, jajan, transport, dst).
  final int openingDompetHarian;

  /// Samarkan saldo seperti mobile banking (default tersamar).
  final bool hideDanaSimpan;
  final bool hideDompetHarian;

  final String avatarColor;
  final bool onboardingDone;
  final String updatedAt;

  int get openingBalance => openingDanaSimpan + openingDompetHarian;

  ProfileModel copyWith({
    String? name,
    int? openingDanaSimpan,
    int? openingDompetHarian,
    bool? hideDanaSimpan,
    bool? hideDompetHarian,
    String? avatarColor,
    bool? onboardingDone,
    String? updatedAt,
  }) {
    return ProfileModel(
      name: name ?? this.name,
      openingDanaSimpan: openingDanaSimpan ?? this.openingDanaSimpan,
      openingDompetHarian: openingDompetHarian ?? this.openingDompetHarian,
      hideDanaSimpan: hideDanaSimpan ?? this.hideDanaSimpan,
      hideDompetHarian: hideDompetHarian ?? this.hideDompetHarian,
      avatarColor: avatarColor ?? this.avatarColor,
      onboardingDone: onboardingDone ?? this.onboardingDone,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() => {
    'id': 1,
    'name': name,
    // Kolom lama dipertahankan = total saldo awal, untuk kompatibilitas.
    'opening_balance': openingBalance,
    'opening_dana_simpan': openingDanaSimpan,
    'opening_dompet_harian': openingDompetHarian,
    'hide_dana_simpan': hideDanaSimpan ? 1 : 0,
    'hide_dompet_harian': hideDompetHarian ? 1 : 0,
    'avatar_color': avatarColor,
    'onboarding_done': onboardingDone ? 1 : 0,
    'updated_at': updatedAt,
  };

  factory ProfileModel.fromMap(Map<String, Object?> map) {
    final legacyOpening = (map['opening_balance'] as int?) ?? 0;
    final hasSplit =
        map['opening_dana_simpan'] != null ||
        map['opening_dompet_harian'] != null;
    return ProfileModel(
      name: (map['name'] as String?) ?? 'Saya',
      openingDanaSimpan: hasSplit
          ? ((map['opening_dana_simpan'] as int?) ?? 0)
          : 0,
      openingDompetHarian: hasSplit
          ? ((map['opening_dompet_harian'] as int?) ?? 0)
          : legacyOpening,
      hideDanaSimpan: ((map['hide_dana_simpan'] as int?) ?? 1) == 1,
      hideDompetHarian: ((map['hide_dompet_harian'] as int?) ?? 1) == 1,
      avatarColor: (map['avatar_color'] as String?) ?? '#280155',
      onboardingDone: ((map['onboarding_done'] as int?) ?? 0) == 1,
      updatedAt:
          (map['updated_at'] as String?) ?? DateTime.now().toIso8601String(),
    );
  }
}
